import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func application(_ sender: NSApplication, openFiles filenames: [String]) {
    for filename in filenames { AuthoraFileOpen.open(URL(fileURLWithPath: filename)) }
    sender.reply(toOpenOrPrint: .success)
  }

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
}

// Read while the OS grants access; pass encrypted bytes rather than file paths.
class AuthoraFileOpen {
  static var channel: FlutterMethodChannel?
  static var ready = false
  static var pending: [String: Any]?
  static func install(_ messenger: FlutterBinaryMessenger) {
    let bridge = FlutterMethodChannel(name: "authly/file_open", binaryMessenger: messenger)
    channel = bridge
    bridge.setMethodCallHandler { call, result in
      guard call.method == "getPending" else { result(FlutterMethodNotImplemented); return }
      ready = true
      result(pending)
      pending = nil
    }
  }
  static func open(_ url: URL) {
    guard ["authora", "tokn"].contains(url.pathExtension.lowercased()) else { return }
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    var payload: [String: Any] = ["name": url.lastPathComponent]
    do {
      let handle = try FileHandle(forReadingFrom: url)
      defer { try? handle.close() }
      let data = try handle.read(upToCount: 5 * 1024 * 1024 + 1) ?? Data()
      payload["bytes"] = FlutterStandardTypedData(bytes: data)
    } catch {
      // Dart presents a safe import error without exposing the file path.
    }
    if ready, let channel = channel { channel.invokeMethod("openFile", arguments: payload) }
    else { pending = payload }
  }
}
