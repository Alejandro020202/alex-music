import Flutter
import Network
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var networkMonitor: NWPathMonitor?
  private var isConnected: Bool = true
  private var isMetered: Bool = false

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // Version & hardware model channel for About / Diagnostics.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ApoloUpdater") {
      let channel = FlutterMethodChannel(
        name: "apolo/updater", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        guard call.method == "versionInfo" else {
          result(FlutterMethodNotImplemented)
          return
        }
        let info = Bundle.main.infoDictionary ?? [:]
        result([
          "versionName": info["CFBundleShortVersionString"] as? String ?? "",
          "versionCode": Int(info["CFBundleVersion"] as? String ?? "") ?? 0,
          "model": AppDelegate.machineModel(),
        ])
      }
    }

    // Native iOS network status (Wi-Fi vs cellular/constrained vs offline)
    // so mobile data quality and Wi-Fi-only Canvas settings work on iPhone.
    let monitor = NWPathMonitor()
    monitor.pathUpdateHandler = { [weak self] path in
      self?.isConnected = (path.status == .satisfied)
      self?.isMetered = path.isExpensive || path.isConstrained
    }
    monitor.start(queue: .main)
    self.networkMonitor = monitor

    if let netRegistrar = engineBridge.pluginRegistry.registrar(forPlugin: "AlexNetwork") {
      let netChannel = FlutterMethodChannel(
        name: "apolo/network", binaryMessenger: netRegistrar.messenger())
      netChannel.setMethodCallHandler { [weak self] call, result in
        guard call.method == "status" else {
          result(FlutterMethodNotImplemented)
          return
        }
        let path = self?.networkMonitor?.currentPath
        let connected = path.map { $0.status == .satisfied } ?? (self?.isConnected ?? true)
        let metered = path.map { $0.isExpensive || $0.isConstrained } ?? (self?.isMetered ?? false)
        result([
          "connected": connected,
          "metered": metered,
        ])
      }
    }
  }

  /// Hardware identifier such as "iPhone14,3" (iPhone 13 Pro Max).
  private static func machineModel() -> String {
    var sys = utsname()
    uname(&sys)
    let id = withUnsafeBytes(of: &sys.machine) { raw in
      String(decoding: raw.prefix(while: { $0 != 0 }), as: UTF8.self)
    }
    return "Apple \(id)"
  }
}
