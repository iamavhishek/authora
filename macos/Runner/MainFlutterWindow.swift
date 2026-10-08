import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    let defaultIcon = NSApp.applicationIconImage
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
      guard call.method == "setLauncherIcon" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let arguments = call.arguments as? [String: Any]
      if arguments?["name"] as? String == "default" {
        NSApp.applicationIconImage = defaultIcon
        result(nil)
        return
      }
      guard let bytes = arguments?["image"] as? FlutterStandardTypedData,
            let source = NSImage(data: bytes.data),
            let argb = arguments?["color"] as? NSNumber else {
        result(FlutterError(code: "invalid_icon", message: "An icon and color are required", details: nil))
        return
      }
      let rgb = argb.uint32Value
      let tint = NSColor(srgbRed: CGFloat((rgb >> 16) & 255) / 255,
                         green: CGFloat((rgb >> 8) & 255) / 255,
                         blue: CGFloat(rgb & 255) / 255, alpha: 1)
      let size = NSSize(width: 1024, height: 1024)
      let logo = NSImage(size: size, flipped: false) { bounds in
        source.draw(in: NSRect(x: -128, y: -128, width: 1280, height: 1280),
                    from: .zero, operation: .sourceOver, fraction: 1)
        tint.setFill()
        bounds.fill(using: .sourceIn)
        return true
      }
      let icon = NSImage(size: size, flipped: false) { bounds in
        NSColor(srgbRed: 245 / 255, green: 248 / 255, blue: 246 / 255, alpha: 1).setFill()
        NSBezierPath(roundedRect: bounds.insetBy(dx: 64, dy: 64),
                     xRadius: 180, yRadius: 180).fill()
        logo.draw(in: bounds, from: .zero, operation: .sourceOver, fraction: 1)
        return true
      }
      NSApp.applicationIconImage = icon
      result(nil)
    }

    super.awakeFromNib()
  }
}
