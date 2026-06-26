import Foundation

final class DefaultReverseGeocodeUseCase: ReverseGeocodeUseCase {

    private let repository: LocationRepository

    init(repository: LocationRepository) {
        self.repository = repository
    }

    func execute(
        latitude: Double,
        longitude: Double
    ) async throws -> String {

        try await repository.reverseGeocode(
            latitude: latitude,
            longitude: longitude
        )
    }
}

