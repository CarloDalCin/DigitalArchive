import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var nativeTabBarFactory: NativeTabBarFactory?
  private var nativeSheetPresenter: NativeSheetPresenter?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // Register optional SwiftUI Platform Views bridge for native iOS Tab Bar & Sheets.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "NativeIosBridgePlugin") {
      let channel = FlutterMethodChannel(
        name: NativeSheetPresenter.channelName,
        binaryMessenger: registrar.messenger()
      )
      let tabBarFactory = NativeTabBarFactory(channel: channel)
      let sheetPresenter = NativeSheetPresenter(
        channel: channel,
        tabBarFactory: tabBarFactory
      )
      registrar.register(tabBarFactory, withId: NativeTabBarFactory.viewType)

      self.nativeTabBarFactory = tabBarFactory
      self.nativeSheetPresenter = sheetPresenter
    }
  }
}
