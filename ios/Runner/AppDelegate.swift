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
      if call.method == "setLauncherIcon" {
        let arguments = call.arguments as? [String: Any]
        let name = arguments?["name"] as? String ?? "default"
        let names = ["emerald", "mint", "cyan", "ocean", "indigo", "violet",
                     "purple", "magenta", "sunset", "amber", "rose", "crimson",
                     "forest", "olive", "lime", "turquoise", "sky", "navy",
                     "lavender", "coral", "copper", "slate"]
        guard name == "default" || names.contains(name) else {
          result(FlutterError(code: "invalid_icon", message: "Unknown launcher icon", details: nil))
          return
        }
        let iconName: String? = name == "default" ? nil : "Tokn_\(name)"
        DispatchQueue.main.async {
          let application = UIApplication.shared
          guard application.supportsAlternateIcons else {
            result(FlutterError(code: "unsupported", message: "Alternate icons unavailable", details: nil))
            return
          }
          if application.alternateIconName == iconName {
            result(nil)
            return
          }
          application.setAlternateIconName(iconName) { error in
            if let error = error {
              result(FlutterError(code: "launcher_icon_failed", message: error.localizedDescription, details: nil))
            } else {
              result(nil)
            }
          }
        }
        return
      }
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
