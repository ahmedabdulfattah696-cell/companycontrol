import UIKit
import Flutter
import GoogleMaps // 1. إضافة استيراد حزمة خرائط غوغل

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    // 2. تزويد التطبيق بمفتاح الـ API الخاص بخرائط غوغل
    GMSServices.provideAPIKey("ضع_مفتاح_API_الخاص_بك_هنا")

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}