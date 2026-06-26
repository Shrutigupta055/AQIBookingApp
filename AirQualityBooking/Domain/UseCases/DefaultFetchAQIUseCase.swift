import Foundation

final class DefaultFetchAQIUseCase: FetchAQIUseCase {

    private let repository: AirQualityRepository

    init(repository: AirQualityRepository) {
        self.repository = repository
    }

    func execute(
        latitude: Double,
        longitude: Double
    ) async throws -> Int {

        try await repository.fetchAQI(
            latitude: latitude,
            longitude: longitude
        )
    }
}

