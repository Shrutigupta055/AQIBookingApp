import Foundation

final class AirQualityRepositoryImpl:
AirQualityRepository {

    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchAQI(
        latitude: Double,
        longitude: Double
    ) async throws -> Int {

        let response: AQIResponseDTO =
            try await apiClient.request(
                endpoint: .airQuality(
                    latitude: latitude,
                    longitude: longitude
                )
            )

        guard response.status == "ok",
              let data = response.data else {
            throw APIError.serverError
        }

        return data.aqi
    }
}
