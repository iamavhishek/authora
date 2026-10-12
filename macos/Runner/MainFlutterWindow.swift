import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    AuthoraFileOpen.install(flutterViewController.engine.binaryMessenger)
    RegisterGeneratedPlugins(registry: flutterViewController)

    let channel = FlutterMethodChannel(
      name: "authly/security",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    )
    channel.setMethodCallHandler { call, result in
      if call.method == "getDeviceAccent" {
        guard let color = NSColor.controlAccentColor.usingColorSpace(.deviceRGB) else {
          result(nil)
          return
        }
        let red = Int((color.redComponent * 255).rounded())
        let green = Int((color.greenComponent * 255).rounded())
        let blue = Int((color.blueComponent * 255).rounded())
        result(0xFF000000 | (red << 16) | (green << 8) | blue)
        return
      }
      result(FlutterMethodNotImplemented)
    }

    super.awakeFromNib()
  }
}
