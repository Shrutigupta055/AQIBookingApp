import Foundation
import CoreLocation
import Combine

@MainActor
final class MapViewModel:
ObservableObject {

    @Published var currentAQI: Int = 0

    @Published var locationA: Location?
    @Published var locationB: Location?

    @Published var bookingState: BookingState = .setA

    @Published var isLoading = false

    private let fetchAQIUseCase:
    FetchAQIUseCase

    private let reverseGeocodeUseCase:
    ReverseGeocodeUseCase

    init(
        fetchAQIUseCase: FetchAQIUseCase,
        reverseGeocodeUseCase: ReverseGeocodeUseCase
    ) {

        self.fetchAQIUseCase = fetchAQIUseCase
        self.reverseGeocodeUseCase =
        reverseGeocodeUseCase
    }

    func updateAQI(
        latitude: Double,
        longitude: Double
    ) {

        Task {

            do {

                currentAQI =
                try await fetchAQIUseCase.execute(
                    latitude: latitude,
                    longitude: longitude
                )

            } catch {

                print(error)
            }
        }
    }

    func buttonTapped(
        latitude: Double,
        longitude: Double
    ) {

        Task {

            do {

                let aqi =
                try await fetchAQIUseCase.execute(
                    latitude: latitude,
                    longitude: longitude
                )

                let address =
                try await reverseGeocodeUseCase
                    .execute(
                        latitude: latitude,
                        longitude: longitude
                    )

                let location = Location(
                    latitude: latitude,
                    longitude: longitude,
                    address: address,
                    aqi: aqi
                )

                switch bookingState {

                case .setA:

                    locationA = location
                    bookingState = .setB

                case .setB:

                    locationB = location
                    bookingState = .book

                case .book:

                    break
                }

            } catch {

                print(error)
            }
        }
    }

    func reset() {

        locationA = nil
        locationB = nil
        bookingState = .setA
    }
}

