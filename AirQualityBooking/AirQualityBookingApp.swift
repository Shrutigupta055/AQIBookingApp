import SwiftUI

@main
struct AirQualityBookingApp: App {

    @UIApplicationDelegateAdaptor(AppDelegate.self)
    var appDelegate

    let container = AppDIContainer()

    var body: some Scene {
        WindowGroup {
            MapScreen(
                viewModel: MapViewModel(
                    fetchAQIUseCase: container.fetchAQIUseCase,
                    reverseGeocodeUseCase: container.reverseGeocodeUseCase,
                    createBookUseCase: container.createBookUseCase,
                    historyUseCase: container.historyUseCase
                )
            )
        }
    }
}
