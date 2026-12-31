import Cocoa
import FlutterMacOS
import LocalAuthentication

class MainFlutterWindow: NSWindow {
  private var vaultLocation: VaultLocationChannel?
  private var ownerCheck: OwnerCheckChannel?
  private var mediaPlayer: MediaPlayerBridge?
  private var mediaThumbnails: MediaThumbnailBridge?
  private var titleBar: TitleBarChannel?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    var windowFrame = self.frame
    if let visible = (self.screen ?? NSScreen.main)?.visibleFrame {
      windowFrame.size.width = min(windowFrame.width, visible.width)
      windowFrame.size.height = min(windowFrame.height, visible.height)
      windowFrame.origin.x = visible.midX - windowFrame.width / 2
      windowFrame.origin.y = visible.midY - windowFrame.height / 2
    }
    self.contentViewController = flutterViewController
    TitleBarChannel.style(self)
    self.setFrame(windowFrame, display: true)
    self.contentMinSize = NSSize(width: 640, height: 480)
    // The autosaved frame remembers size and position. System window restoration
    // would run later and override it.
    self.isRestorable = false
    self.setFrameAutosaveName("OrbitMainWindow")

    RegisterGeneratedPlugins(registry: flutterViewController)
    vaultLocation = VaultLocationChannel(
      messenger: flutterViewController.engine.binaryMessenger, window: self)
    ownerCheck = OwnerCheckChannel(messenger: flutterViewController.engine.binaryMessenger)
    mediaPlayer = MediaPlayerBridge(
      registrar: flutterViewController.registrar(forPlugin: "OrbitMediaPlayer"), window: self)
    mediaThumbnails = MediaThumbnailBridge(
      messenger: flutterViewController.engine.binaryMessenger)
    titleBar = TitleBarChannel(
      messenger: flutterViewController.engine.binaryMessenger, window: self)

    super.awakeFromNib()
  }
}

/// Flutter draws the toolbar under a transparent title bar, so window moves and
/// title bar double-clicks have to come back from Dart.
final class TitleBarChannel {
  private let channel: FlutterMethodChannel
  private weak var window: NSWindow?
  private var observers: [NSObjectProtocol] = []

  static func style(_ window: NSWindow) {
    window.styleMask.insert(.fullSizeContentView)
    window.titlebarAppearsTransparent = true
    window.titleVisibility = .hidden
    // An empty toolbar only makes the title bar tall enough to center the
    // window buttons beside Orbit's own controls.
    window.toolbar = NSToolbar(identifier: "OrbitToolbar")
    window.toolbarStyle = .unified
    window.titlebarSeparatorStyle = .none
  }

  init(messenger: FlutterBinaryMessenger, window: NSWindow) {
    channel = FlutterMethodChannel(name: "orbit/window", binaryMessenger: messenger)
    self.window = window
    channel.setMethodCallHandler { [weak self] call, result in
      guard let window = self?.window else { return result(nil) }
      switch call.method {
      case "startDrag":
        if let event = NSApp.currentEvent, event.type == .leftMouseDragged {
          window.performDrag(with: event)
        }
        result(nil)
      case "titleBarDoubleClick":
        switch UserDefaults.standard.string(forKey: "AppleActionOnDoubleClick") {
        case "Minimize": window.performMiniaturize(nil)
        case "None": break
        default: window.performZoom(nil)
        }
        result(nil)
      case "takeClipboard": result(NSPasteboard.general.clearContents())
      case "clipboardMark": result(NSPasteboard.general.changeCount)
      default: result(FlutterMethodNotImplemented)
      }
    }
    // The empty toolbar would cover the content in full screen.
    observe(NSWindow.willEnterFullScreenNotification) { $0.toolbar?.isVisible = false }
    observe(NSWindow.willExitFullScreenNotification) { $0.toolbar?.isVisible = true }
  }

  deinit { observers.forEach(NotificationCenter.default.removeObserver) }

  private func observe(_ name: NSNotification.Name, _ change: @escaping (NSWindow) -> Void) {
    observers.append(
      NotificationCenter.default.addObserver(forName: name, object: window, queue: .main) {
        [weak self] _ in
        guard let self, let window = self.window else { return }
        change(window)
        self.channel.invokeMethod(
          "fullScreen", arguments: name == NSWindow.willEnterFullScreenNotification)
      })
  }
}

/// Confirms the Mac's owner with Touch ID or the login password before a secret
/// is shown. The rest of `orbit/app_lock` is not implemented here, so app lock
/// stays unavailable on the Mac.
final class OwnerCheckChannel {
  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "orbit/app_lock", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "confirmOwner",
        let reason = (call.arguments as? [String: String])?["reason"], !reason.isEmpty
      else { return result(FlutterMethodNotImplemented) }
      let context = LAContext()
      var error: NSError?
      guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
        // Without a login password there is nothing to check against.
        return result((error as? LAError)?.code == .passcodeNotSet)
      }
      context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { ok, _ in
        DispatchQueue.main.async { result(ok) }
      }
    }
  }
}

/// Lets the user pick the vault folder and remembers it with a security-scoped
/// bookmark. Access stays open until the app quits because the database does.
final class VaultLocationChannel {
  private static let bookmarkKey = "OrbitVaultLocationBookmark"
  private let channel: FlutterMethodChannel
  private weak var window: NSWindow?
  private var active: URL?

  init(messenger: FlutterBinaryMessenger, window: NSWindow) {
    channel = FlutterMethodChannel(name: "orbit/vault_location", binaryMessenger: messenger)
    self.window = window
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(nil) }
      switch call.method {
      case "choose": self.choose(call.arguments as? [String: String] ?? [:], result)
      case "resolve": self.resolve(result)
      case "clear":
        UserDefaults.standard.removeObject(forKey: Self.bookmarkKey)
        self.activate(nil)
        result(nil)
      default: result(FlutterMethodNotImplemented)
      }
    }
  }

  private func choose(_ arguments: [String: String], _ result: @escaping FlutterResult) {
    guard let window else { return result(nil) }
    let panel = NSOpenPanel()
    panel.canChooseFiles = false
    panel.canChooseDirectories = true
    panel.canCreateDirectories = true
    panel.message = arguments["message"]
    panel.prompt = arguments["button"]
    panel.beginSheetModal(for: window) { response in
      guard response == .OK, let url = panel.url else { return result(nil) }
      do {
        try self.save(url)
        self.activate(url)
        result(url.path)
      } catch {
        result(FlutterError(code: "bookmark_failed", message: nil, details: nil))
      }
    }
  }

  private func resolve(_ result: @escaping FlutterResult) {
    guard let data = UserDefaults.standard.data(forKey: Self.bookmarkKey) else {
      return result(nil)
    }
    do {
      var stale = false
      let url = try URL(
        resolvingBookmarkData: data, options: .withSecurityScope, relativeTo: nil,
        bookmarkDataIsStale: &stale)
      if url != active {
        guard activate(url) else { throw CocoaError(.fileReadNoPermission) }
      }
      guard try url.checkResourceIsReachable() else { throw CocoaError(.fileNoSuchFile) }
      if stale { try? save(url) }
      result(url.path)
    } catch {
      result(FlutterError(code: "folder_missing", message: nil, details: nil))
    }
  }

  private func save(_ url: URL) throws {
    let data = try url.bookmarkData(
      options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
    UserDefaults.standard.set(data, forKey: Self.bookmarkKey)
  }

  @discardableResult
  private func activate(_ url: URL?) -> Bool {
    let opened = url?.startAccessingSecurityScopedResource() ?? true
    active?.stopAccessingSecurityScopedResource()
    active = opened ? url : nil
    return opened
  }
}
