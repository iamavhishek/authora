import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  static var screenPrivacyEnabled = true

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    AuthoraFileOpen.install(engineBridge.applicationRegistrar.messenger())
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "authly/security",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "setScreenPrivacy" else {
        if call.method == "copySensitiveCode",
           let arguments = call.arguments as? [String: Any],
           let code = arguments["code"] as? String {
          UIPasteboard.general.setItems(
            [["public.utf8-plain-text": code]],
            options: [
              .localOnly: true,
              .expirationDate: Date().addingTimeInterval(31)
            ]
          )
          result(nil)
          return
        }
        result(FlutterMethodNotImplemented)
        return
      }
      let arguments = call.arguments as? [String: Any]
      AppDelegate.screenPrivacyEnabled = arguments?["enabled"] as? Bool ?? true
      result(nil)
    }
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
