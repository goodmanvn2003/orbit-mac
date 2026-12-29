import AVFoundation
import Cocoa
import FlutterMacOS

/// Hands decoded frames to Flutter. Flutter asks for them on its raster thread.
private final class VideoFrames: NSObject, FlutterTexture {
  let output: AVPlayerItemVideoOutput = {
    let output = AVPlayerItemVideoOutput(outputSettings: [
      kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
      kCVPixelBufferMetalCompatibilityKey as String: true,
      kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
      // Flutter draws sRGB, so HDR video is converted here.
      AVVideoColorPropertiesKey: [
        AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_709_2,
        AVVideoTransferFunctionKey: AVVideoTransferFunction_ITU_R_709_2,
        AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_709_2,
      ],
    ])
    output.suppressesPlayerRendering = true
    return output
  }()
  private let lock = NSLock()
  private var latest: CVPixelBuffer?

  /// Fetches the frame that is due now. Returns false if nothing changed.
  func update() -> Bool {
    let time = output.itemTime(forHostTime: CACurrentMediaTime())
    guard output.hasNewPixelBuffer(forItemTime: time),
      let buffer = output.copyPixelBuffer(forItemTime: time, itemTimeForDisplay: nil)
    else { return false }
    lock.lock()
    latest = buffer
    lock.unlock()
    return true
  }

  func copyPixelBuffer() -> Unmanaged<CVPixelBuffer>? {
    lock.lock()
    defer { lock.unlock() }
    return latest.map(Unmanaged.passRetained)
  }
}

/// AVPlayer behind the `orbit/media3` channel that Android serves with Media3.
/// Methods, arguments, and events match `OrbitMedia3Bridge.kt`.
final class MediaPlayerBridge: NSObject, AVPlayerItemLegibleOutputPushDelegate {
  // ExoPlayer's Player.STATE_* values, which the Dart side expects.
  private enum State: Int { case idle = 1, buffering, ready, ended }
  private enum Group: Int { case audio, text }

  private struct Track {
    let option: AVMediaSelectionOption
    let group: AVMediaSelectionGroup
  }

  private let channel: FlutterMethodChannel
  private let textures: FlutterTextureRegistry
  private weak var window: NSWindow?

  private var player: AVPlayer?
  private var item: AVPlayerItem?
  private var loader: MediaStreamLoader?
  private var frames: VideoFrames?
  private var textureId: Int64?
  private var observers: [NSKeyValueObservation] = []
  private var notifications: [NSObjectProtocol] = []
  private var timeObserver: Any?
  private var displayLink: Timer?
  private var idleFrames = 0
  private var openResult: FlutterResult?
  private var openTask: Task<Void, Never>?
  private var tracks: [Group: [Track]] = [:]
  private var cues: [String] = []
  private var wantsPlay = false
  private var speed: Float = 1
  private var ended = false
  private var seekTarget: CMTime?
  private var seekCount = 0
  private var lastError: String?
  private var emitScheduled = false
  private var awake: NSObjectProtocol?

  init(registrar: FlutterPluginRegistrar, window: NSWindow) {
    channel = FlutterMethodChannel(name: "orbit/media3", binaryMessenger: registrar.messenger)
    textures = registrar.textures
    self.window = window
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in self?.handle(call, result) }
  }

  // MARK: Calls

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    func badArguments(_ message: String) {
      result(FlutterError(code: "bad_args", message: message, details: nil))
    }
    switch call.method {
    case "create": return result(create())
    case "release":
      release()
      return result(true)
    case "enterPip", "isInPip", "startBackground", "stopBackground": return result(false)
    case "setFullscreen":
      guard let enabled = args["enabled"] as? Bool else { return badArguments("Invalid flag.") }
      if let window, window.styleMask.contains(.fullScreen) != enabled {
        window.toggleFullScreen(nil)
      }
      return result(true)
    default: break
    }
    guard let player else {
      return result(
        FlutterError(code: "no_player", message: "Player is not created.", details: nil))
    }
    switch call.method {
    case "open":
      guard let url = MediaStreamLoader.validate(args["url"]) else {
        return badArguments("Media URL must use a loopback stream URL.")
      }
      let start = (args["startPositionMs"] as? NSNumber)?.int64Value ?? 0
      guard start >= 0 else { return badArguments("Invalid start position.") }
      open(url, startMs: start, autoPlay: args["autoPlay"] as? Bool ?? true, result)
      return
    case "play":
      wantsPlay = true
      player.rate = speed
      startDisplayLink()
    case "pause":
      wantsPlay = false
      player.pause()
    case "seekTo":
      guard let ms = (args["ms"] as? NSNumber)?.int64Value, ms >= 0 else {
        return badArguments("Invalid seek position.")
      }
      seek(to: ms)
    case "setSpeed":
      guard let value = (args["speed"] as? NSNumber)?.floatValue, (0.25...4).contains(value) else {
        return badArguments("Invalid playback speed.")
      }
      speed = value
      if wantsPlay && !ended { player.rate = value }
    case "setVolume":
      guard let value = (args["volume"] as? NSNumber)?.floatValue, (0...1).contains(value) else {
        return badArguments("Invalid volume.")
      }
      player.volume = value
    case "getTracks": return result(trackState())
    case "selectTrack":
      guard let group: Group = ["audio": .audio, "text": .text][args["type"] as? String ?? ""]
      else { return badArguments("Track type must be audio or text.") }
      let choices = tracks[group] ?? []
      if let index = (args["trackIndex"] as? NSNumber)?.intValue {
        guard choices.indices.contains(index) else { return badArguments("Track not found.") }
        item?.select(choices[index].option, in: choices[index].group)
      } else {
        guard group == .text else { return badArguments("Audio track index is required.") }
        turnOffText()
      }
    case "setTextEnabled":
      guard let enabled = args["enabled"] as? Bool else { return badArguments("Invalid flag.") }
      if !enabled {
        turnOffText()
      } else if let first = tracks[.text]?.first, !isSelected(first) {
        item?.select(first.option, in: first.group)
      }
    default: return result(FlutterMethodNotImplemented)
    }
    scheduleEmit()
    result(true)
  }

  private func create() -> Int64? {
    if player != nil { return textureId }
    let frames = VideoFrames()
    let player = AVPlayer()
    player.allowsExternalPlayback = false
    self.player = player
    self.frames = frames
    textureId = textures.register(frames)
    observers.append(
      player.observe(\.timeControlStatus) { [weak self] _, _ in
        DispatchQueue.main.async { self?.scheduleEmit() }
      })
    timeObserver = player.addPeriodicTimeObserver(
      forInterval: CMTime(value: 1, timescale: 4), queue: .main
    ) { [weak self] _ in self?.scheduleEmit() }
    return textureId
  }

  /// Answers once the file is ready or has failed, so the caller knows the
  /// duration and never shows a player for a file that cannot play.
  private func open(
    _ url: URL, startMs: Int64, autoPlay: Bool, _ result: @escaping FlutterResult
  ) {
    closeItem()
    wantsPlay = autoPlay
    openResult = result
    let loader = MediaStreamLoader(source: url)
    self.loader = loader
    let asset = loader.makeAsset()
    openTask = Task { @MainActor [weak self] in
      do {
        let prepared = try await Self.prepare(asset)
        guard let self, self.loader === loader else { return }
        self.start(prepared, startMs: startMs)
      } catch {
        guard let self, self.loader === loader else { return }
        self.fail(error)
      }
    }
  }

  private struct Prepared {
    let item: AVPlayerItem
    let tracks: [Group: [Track]]
  }

  private enum MediaError: LocalizedError {
    case unsupported
    var errorDescription: String? { "The file format or codec is not supported." }
  }

  private static func prepare(_ asset: AVURLAsset) async throws -> Prepared {
    let (playable, _) = try await asset.load(.isPlayable, .duration)
    guard playable else { throw MediaError.unsupported }
    let video = try await asset.loadTracks(withMediaType: .video)
    var rotated = false
    if let first = video.first {
      let (transform, decodable, _) = try await first.load(
        .preferredTransform, .isDecodable, .naturalSize)
      // Sound alone would play over a black picture.
      guard decodable else { throw MediaError.unsupported }
      rotated = !transform.isIdentity
    }
    let item = AVPlayerItem(asset: asset)
    item.audioTimePitchAlgorithm = .timeDomain
    item.preferredForwardBufferDuration = 30
    if rotated {
      // Raw frames ignore the rotation phones record. A composition applies it.
      item.videoComposition = AVVideoComposition(propertiesOf: asset)
    }
    var tracks: [Group: [Track]] = [:]
    for (group, characteristic) in [
      (Group.audio, AVMediaCharacteristic.audible), (.text, .legible),
    ] {
      guard let selection = try? await asset.loadMediaSelectionGroup(for: characteristic)
      else { continue }
      tracks[group] = AVMediaSelectionGroup.mediaSelectionOptions(
        from: selection.options,
        withoutMediaCharacteristics: [.containsOnlyForcedSubtitles]
      ).map { Track(option: $0, group: selection) }
    }
    return Prepared(item: item, tracks: tracks)
  }

  private func start(_ prepared: Prepared, startMs: Int64) {
    guard let player, let frames else { return }
    let item = prepared.item
    self.item = item
    tracks = prepared.tracks
    item.add(frames.output)
    let captions = AVPlayerItemLegibleOutput()
    captions.suppressesPlayerRendering = true
    captions.setDelegate(self, queue: .main)
    item.add(captions)
    observers.append(
      item.observe(\.status) { [weak self] item, _ in
        DispatchQueue.main.async { self?.statusChanged(item) }
      })
    observers.append(
      item.observe(\.presentationSize) { [weak self] _, _ in
        DispatchQueue.main.async { self?.scheduleEmit() }
      })
    let center = NotificationCenter.default
    notifications.append(
      center.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main) {
        [weak self] _ in
        self?.ended = true
        self?.wantsPlay = false
        self?.scheduleEmit()
      })
    notifications.append(
      center.addObserver(
        forName: .AVPlayerItemFailedToPlayToEndTime, object: item, queue: .main
      ) { [weak self] note in
        self?.fail(note.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? Error)
      })
    player.replaceCurrentItem(with: item)
    if startMs > 0 { seek(to: startMs) }
    if wantsPlay { player.rate = speed }
    startDisplayLink()
  }

  private func statusChanged(_ item: AVPlayerItem) {
    guard item === self.item else { return }
    switch item.status {
    case .failed: fail(item.error)
    case .readyToPlay:
      // The caller reads the duration right after this answer.
      emit()
      openResult?(true)
      openResult = nil
    default: break
    }
  }

  private func fail(_ error: Error?) {
    let detail = error.map { error -> String in
      let error = error as NSError
      return "\(error.localizedDescription) (\(error.domain) \(error.code))"
    }
    let message = detail ?? "Playback failed."
    wantsPlay = false
    player?.pause()
    if let result = openResult {
      openResult = nil
      result(FlutterError(code: "ERROR_CODE_PLAYBACK", message: message, details: nil))
    } else {
      lastError = "ERROR_CODE_PLAYBACK: \(message)"
      scheduleEmit()
    }
  }

  private func seek(to ms: Int64) {
    guard let player else { return }
    let time = CMTime(value: ms, timescale: 1000)
    ended = false
    seekTarget = time
    seekCount += 1
    let current = seekCount
    startDisplayLink()
    player.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
      DispatchQueue.main.async {
        guard let self, self.seekCount == current else { return }
        self.seekTarget = nil
        self.startDisplayLink()
        self.scheduleEmit()
      }
    }
  }

  // MARK: Teardown

  func release() {
    closeItem()
    if let timeObserver { player?.removeTimeObserver(timeObserver) }
    timeObserver = nil
    observers.removeAll()
    player = nil
    frames = nil
    if let textureId { textures.unregisterTexture(textureId) }
    textureId = nil
    speed = 1
  }

  private func closeItem() {
    openTask?.cancel()
    openTask = nil
    openResult?(false)
    openResult = nil
    displayLink?.invalidate()
    displayLink = nil
    keepAwake(false)
    notifications.forEach(NotificationCenter.default.removeObserver)
    notifications.removeAll()
    // The first observer belongs to the player, the rest to the item.
    observers.removeSubrange(min(1, observers.count)...)
    player?.pause()
    player?.replaceCurrentItem(with: nil)
    item?.outputs.forEach { item?.remove($0) }
    item = nil
    loader?.stop()
    loader = nil
    tracks = [:]
    cues = []
    wantsPlay = false
    ended = false
    seekTarget = nil
    seekCount += 1
    lastError = nil
  }

  // MARK: Frames

  /// Runs while frames can change, and stops itself soon after they settle.
  private func startDisplayLink() {
    idleFrames = 0
    guard displayLink == nil, item != nil else { return }
    let timer = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak self] _ in self?.tick() }
    timer.tolerance = 0
    // Common modes keep the picture moving while a menu or resize is active.
    RunLoop.main.add(timer, forMode: .common)
    displayLink = timer
  }

  private func tick() {
    guard let frames, let textureId else { return }
    if frames.update() {
      idleFrames = 0
      textures.textureFrameAvailable(textureId)
      return
    }
    idleFrames += 1
    if idleFrames > 120, !wantsPlay, seekTarget == nil {
      displayLink?.invalidate()
      displayLink = nil
    }
  }

  // MARK: Tracks and subtitles

  private func isSelected(_ track: Track) -> Bool {
    item?.currentMediaSelection.selectedMediaOption(in: track.group) == track.option
  }

  private func turnOffText() {
    if let group = tracks[.text]?.first?.group { item?.select(nil, in: group) }
    cues = []
  }

  private func trackState() -> [String: Any?] {
    func describe(_ group: Group) -> ([[String: Any?]], [String: Any]?) {
      var selected: [String: Any]?
      let list = (tracks[group] ?? []).enumerated().map { index, track -> [String: Any?] in
        let active = isSelected(track)
        if active { selected = ["groupIndex": group.rawValue, "trackIndex": index] }
        return [
          "index": index, "groupIndex": group.rawValue, "trackIndex": index,
          "language": track.option.extendedLanguageTag, "label": track.option.displayName,
          "codec": "", "selected": active,
        ]
      }
      return (list, selected)
    }
    let (audio, selectedAudio) = describe(.audio)
    let (text, selectedText) = describe(.text)
    return [
      "audioTracks": audio, "subtitleTracks": text,
      "selectedAudio": selectedAudio, "selectedText": selectedText,
    ]
  }

  func legibleOutput(
    _ output: AVPlayerItemLegibleOutput, didOutputAttributedStrings strings: [NSAttributedString],
    nativeSampleBuffers: [Any], forItemTime itemTime: CMTime
  ) {
    cues = strings.map(\.string)
    scheduleEmit()
  }

  // MARK: Events

  private func scheduleEmit() {
    guard player != nil, !emitScheduled else { return }
    emitScheduled = true
    DispatchQueue.main.async { [weak self] in
      self?.emitScheduled = false
      self?.emit()
    }
  }

  private func emit() {
    guard let player else { return }
    func ms(_ time: CMTime) -> Int64 {
      time.isNumeric ? max(0, Int64(time.seconds * 1000)) : 0
    }
    let size = item?.presentationSize ?? .zero
    let playing = player.timeControlStatus == .playing && !ended
    let waiting = item != nil && !ended
      && (item?.status == .unknown || player.timeControlStatus == .waitingToPlayAtSpecifiedRate)
    let state: State =
      item == nil ? .idle : ended ? .ended : waiting ? .buffering : .ready
    let position = seekTarget ?? player.currentTime()
    let buffered = item?.loadedTimeRanges.map(\.timeRangeValue)
      .first { $0.containsTime(position) }?.end
    keepAwake(playing && size.width > 0)
    var event = trackState()
    event["playing"] = playing
    event["playbackState"] = state.rawValue
    event["isBuffering"] = waiting
    event["ended"] = ended
    event["positionMs"] = ms(position)
    event["durationMs"] = ms(item?.duration ?? .zero)
    event["bufferedMs"] = ms(buffered ?? position)
    event["speed"] = Double(speed)
    event["videoWidth"] = Int(size.width)
    event["videoHeight"] = Int(size.height)
    event["pip"] = false
    event["error"] = lastError
    event["cues"] = cues
    channel.invokeMethod("onMediaEvent", arguments: event)
  }

  private func keepAwake(_ enabled: Bool) {
    if enabled, awake == nil {
      awake = ProcessInfo.processInfo.beginActivity(
        options: [.idleDisplaySleepDisabled, .userInitiated], reason: "Playing a video")
    } else if !enabled, let activity = awake {
      ProcessInfo.processInfo.endActivity(activity)
      awake = nil
    }
  }
}
