import UIKit
import GoogleMaps

final class AppDelegate: NSObject, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {

        GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")

        print("Google Maps Initialized")

        return true
    }
}
