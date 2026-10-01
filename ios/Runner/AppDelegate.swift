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
