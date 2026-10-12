import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    for context in connectionOptions.urlContexts { AuthoraFileOpen.open(context.url) }
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    let otherURLs = Set(URLContexts.filter { !["authora", "tokn"].contains($0.url.pathExtension.lowercased()) })
    for context in URLContexts where ["authora", "tokn"].contains(context.url.pathExtension.lowercased()) { AuthoraFileOpen.open(context.url) }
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
