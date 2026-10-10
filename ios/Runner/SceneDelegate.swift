import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    for context in connectionOptions.urlContexts { ToknFileOpen.open(context.url) }
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    let otherURLs = Set(URLContexts.filter { $0.url.pathExtension.lowercased() != "tokn" })
    for context in URLContexts where context.url.pathExtension.lowercased() == "tokn" { ToknFileOpen.open(context.url) }
    if !otherURLs.isEmpty { super.scene(scene, openURLContexts: otherURLs) }
  }

  private var privacyShield: UIView?

  override func sceneWillResignActive(_ scene: UIScene) {
    super.sceneWillResignActive(scene)
    guard AppDelegate.screenPrivacyEnabled,
          privacyShield == nil,
          let windowScene = scene as? UIWindowScene,
          let window = windowScene.windows.first else { return }
    let shield = UIView()
    shield.backgroundColor = .systemBackground
    shield.frame = window.bounds
    shield.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    window.addSubview(shield)
    privacyShield = shield
  }

  override func sceneDidBecomeActive(_ scene: UIScene) {
    super.sceneDidBecomeActive(scene)
    privacyShield?.removeFromSuperview()
    privacyShield = nil
  }
}
