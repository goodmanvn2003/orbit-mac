import AVFoundation
import Cocoa
import FlutterMacOS
import ImageIO
import UniformTypeIdentifiers

/// Video frames, audio artwork, and image thumbnails as small JPEGs.
/// Matches `ThumbnailBridge.kt`. Results stay in memory.
final class MediaThumbnailBridge {
  private static let maxDimension = 256
  private static let maxImageBytes = 32 * 1024 * 1024
  private static let maxImageDimension = 16384
  private static let maxJpegBytes = 512 * 1024

  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "orbit/thumbnails", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "videoThumbnail", "audioArtwork":
        guard let url = MediaStreamLoader.validate(args["url"]) else {
          return result(
            FlutterError(
              code: "bad_url", message: "Thumbnail source must be a loopback stream URL.",
              details: nil))
        }
        let video = call.method == "videoThumbnail"
        Task.detached(priority: .utility) {
          let image = await Self.media(url, seconds: video ? 30 : 9) { asset in
            video ? try await Self.frame(asset) : try await Self.artwork(asset)
          }
          let payload = image.flatMap(Self.encode)
          await MainActor.run { result(payload) }
        }
      case "imageThumbnail":
        let data = (args["bytes"] as? FlutterStandardTypedData)?.data
        let path = args["path"] as? String
        Task.detached(priority: .utility) {
          let payload = Self.image(data: data, path: path).flatMap(Self.encode)
          await MainActor.run { result(payload) }
        }
      default: result(FlutterMethodNotImplemented)
      }
    }
  }

  /// Runs [work] on the stream and gives up after [seconds]. Stopping the
  /// loader fails its pending reads, which ends the work.
  private static func media(
    _ url: URL, seconds: Double, _ work: (AVURLAsset) async throws -> CGImage?
  ) async -> CGImage? {
    let loader = MediaStreamLoader(source: url)
    let deadline = DispatchWorkItem { loader.stop() }
    DispatchQueue.global().asyncAfter(deadline: .now() + seconds, execute: deadline)
    defer {
      deadline.cancel()
      loader.stop()
    }
    return try? await work(loader.makeAsset())
  }

  private static func frame(_ asset: AVURLAsset) async throws -> CGImage? {
    let duration = try await asset.load(.duration).seconds
    let generator = AVAssetImageGenerator(asset: asset)
    generator.appliesPreferredTrackTransform = true
    generator.maximumSize = CGSize(width: maxDimension, height: maxDimension)
    let target = duration.isFinite ? min(1, duration / 10) : 0
    for seconds in target > 0 ? [target, 0] : [0] {
      let time = CMTime(seconds: seconds, preferredTimescale: 600)
      if let image = try? generator.copyCGImage(at: time, actualTime: nil) { return image }
    }
    return nil
  }

  private static func artwork(_ asset: AVURLAsset) async throws -> CGImage? {
    let items = AVMetadataItem.metadataItems(
      from: try await asset.load(.commonMetadata), filteredByIdentifier: .commonIdentifierArtwork)
    guard let data = try await items.first?.load(.dataValue), data.count <= 4 * 1024 * 1024
    else { return nil }
    return image(data: data, path: nil)
  }

  private static func image(data: Data?, path: String?) -> CGImage? {
    let options = [kCGImageSourceShouldCache: false] as CFDictionary
    let source: CGImageSource?
    if let data {
      guard !data.isEmpty, data.count <= maxImageBytes else { return nil }
      source = CGImageSourceCreateWithData(data as CFData, options)
    } else if let path {
      source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, options)
    } else {
      return nil
    }
    guard let source,
      let info = CGImageSourceCopyPropertiesAtIndex(source, 0, options) as? [CFString: Any],
      let width = info[kCGImagePropertyPixelWidth] as? Int, width <= maxImageDimension,
      let height = info[kCGImagePropertyPixelHeight] as? Int, height <= maxImageDimension
    else { return nil }
    return CGImageSourceCreateThumbnailAtIndex(
      source, 0,
      [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceCreateThumbnailWithTransform: true,
        kCGImageSourceThumbnailMaxPixelSize: maxDimension,
      ] as CFDictionary)
  }

  /// Draws onto white, since JPEG has no transparency, and averages the color.
  private static func encode(_ image: CGImage) -> [String: Any]? {
    let width = image.width
    let height = image.height
    guard width > 0, height > 0, width <= maxDimension, height <= maxDimension,
      let context = CGContext(
        data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
    else { return nil }
    let bounds = CGRect(x: 0, y: 0, width: width, height: height)
    context.setFillColor(.white)
    context.fill(bounds)
    context.draw(image, in: bounds)
    guard let flat = context.makeImage(),
      let pixels = context.data?.assumingMemoryBound(to: UInt8.self)
    else { return nil }
    var sums = [0, 0, 0]
    let count = width * height
    for index in 0..<count {
      for channel in 0..<3 { sums[channel] += Int(pixels[index * 4 + channel]) }
    }
    let jpeg = NSMutableData()
    guard
      let destination = CGImageDestinationCreateWithData(
        jpeg, UTType.jpeg.identifier as CFString, 1, nil)
    else { return nil }
    CGImageDestinationAddImage(
      destination, flat, [kCGImageDestinationLossyCompressionQuality: 0.75] as CFDictionary)
    guard CGImageDestinationFinalize(destination), jpeg.length <= maxJpegBytes else { return nil }
    return [
      "jpeg": FlutterStandardTypedData(bytes: jpeg as Data), "color": sums.map { $0 / count },
    ]
  }
}
