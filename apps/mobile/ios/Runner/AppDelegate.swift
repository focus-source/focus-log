import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var audioBridge: AudioCaptureBridge?
  private var liveTimerBridge: LiveTimerBridge?
  private var appShieldBridge: AppShieldBridge?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let messenger = engineBridge.applicationRegistrar.messenger()
    let callbackApi = NativeBridgeCallbackApi(binaryMessenger: messenger)
    let audio = AudioCaptureBridge(callbackApi: callbackApi)
    let timer = LiveTimerBridge()
    let shield = AppShieldBridge()

    audioBridge = audio
    liveTimerBridge = timer
    appShieldBridge = shield

    AudioCaptureApiSetup.setUp(binaryMessenger: messenger, api: audio)
    LiveTimerApiSetup.setUp(binaryMessenger: messenger, api: timer)
    AppShieldApiSetup.setUp(binaryMessenger: messenger, api: shield)
  }
}
