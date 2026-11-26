import FirebaseAppCheck
import FirebaseCore
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    #if !DEBUG
      // FlutterFire's native registration can initialize Firebase before Dart
      // selects a provider. Bind App Attest before any Firebase client starts.
      let providerFactory = DogalityAppAttestFactory()
      AppCheck.setAppCheckProviderFactory(providerFactory)
      if FirebaseApp.app() == nil {
        FirebaseApp.configure()
      }
      _ = AppCheck.appCheck()
    #endif
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    #if !DEBUG
      // The App Check Flutter plugin installs its own factory on registration.
      AppCheck.setAppCheckProviderFactory(providerFactory)
    #endif
  }

  override func application(
    _ application: UIApplication,
    supportedInterfaceOrientationsFor window: UIWindow?
  ) -> UIInterfaceOrientationMask {
    return [.portrait, .landscapeLeft, .landscapeRight]
  }
}

#if !DEBUG
  private final class DogalityAppAttestFactory: NSObject, AppCheckProviderFactory {
    func createProvider(with app: FirebaseApp) -> (any AppCheckProvider)? {
      AppAttestProvider(app: app)
    }
  }
#endif
