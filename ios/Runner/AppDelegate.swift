import Darwin
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let deviceChannelName = "app.creat1ne/device"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    guard let controller = window?.rootViewController as? FlutterViewController else {
      return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    let channel = FlutterMethodChannel(
      name: deviceChannelName,
      binaryMessenger: controller.binaryMessenger
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "getDeviceInfo" else {
        result(FlutterMethodNotImplemented)
        return
      }

      var systemInfo = utsname()
      uname(&systemInfo)
      let machine = withUnsafePointer(to: &systemInfo.machine) {
        $0.withMemoryRebound(to: CChar.self, capacity: 1) {
          String(cString: $0)
        }
      }

      let device = UIDevice.current
      result([
        "machine": machine,
        "name": device.name,
        "systemName": device.systemName,
        "systemVersion": device.systemVersion,
        "systemBuild": Self.systemBuildVersion(),
      ])
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private static func systemBuildVersion() -> String {
    var size: size_t = 0
    guard sysctlbyname("kern.osversion", nil, &size, nil, 0) == 0 else {
      return "unknown"
    }

    var value = [CChar](repeating: 0, count: size)
    guard sysctlbyname("kern.osversion", &value, &size, nil, 0) == 0 else {
      return "unknown"
    }

    return String(cString: value)
  }
}
