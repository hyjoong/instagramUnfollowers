import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      registerAppLocaleChannel(controller.binaryMessenger)
      registerInstagramStoryChannel(controller.binaryMessenger)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Keeps the per-app language (Settings › TrackFollows › Language) in step
  /// with the language picked inside the app. iOS stores it as AppleLanguages
  /// in the app's own defaults domain and relaunches the app when it changes.
  private func registerAppLocaleChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "trackfollows/app_locale", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let defaults = UserDefaults.standard
      let key = "AppleLanguages"
      switch call.method {
      case "get":
        // Only the app's own domain: the global domain holds the device list.
        let domain = Bundle.main.bundleIdentifier.flatMap { defaults.persistentDomain(forName: $0) }
        result((domain?[key] as? [String])?.first)
      case "set":
        if let code = call.arguments as? String {
          defaults.set([code], forKey: key)
        } else {
          defaults.removeObject(forKey: key)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// Opens Instagram's story composer with the year-in-review card as the
  /// background (Meta "Sharing to Stories"). Returns false when there is no
  /// app ID or Instagram is not installed, so Dart falls back to the share sheet.
  private func registerInstagramStoryChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "trackfollows/instagram_story", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "share" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let args = call.arguments as? [String: Any],
            let image = (args["image"] as? FlutterStandardTypedData)?.data,
            let appId = args["appId"] as? String,
            !appId.isEmpty,
            let encodedId = appId.addingPercentEncoding(withAllowedCharacters: .alphanumerics),
            let url = URL(string: "instagram-stories://share?source_application=\(encodedId)"),
            UIApplication.shared.canOpenURL(url) else {
        result(false)
        return
      }
      // Instagram reads the image from the pasteboard; let it expire shortly.
      UIPasteboard.general.setItems(
        [["com.instagram.sharedSticker.backgroundImage": image]],
        options: [.expirationDate: Date().addingTimeInterval(5 * 60)]
      )
      UIApplication.shared.open(url, options: [:]) { opened in
        result(opened)
      }
    }
  }
}
