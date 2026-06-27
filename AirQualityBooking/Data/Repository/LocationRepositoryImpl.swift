import Foundation

final class LocationRepositoryImpl:
LocationRepository {

    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func reverseGeocode(
        latitude: Double,
        longitude: Double
    ) async throws -> String {

        if let cached = await LocationCacheManager
            .shared
            .get(
                latitude: latitude,
                longitude: longitude
            ) {

            return cached
        }

        let response: ReverseGeocodeDTO =
        try await apiClient.request(
            endpoint: .reverseGeocode(
                latitude: latitude,
                longitude: longitude
            )
        )

        let sorted = response
            .localityInfo
            .administrative
            .sorted { $0.order > $1.order }

        let address =
            sorted
            .prefix(2)
            .map { $0.name }
            .joined(separator: ", ")

        await LocationCacheManager
            .shared
            .save(
                latitude: latitude,
                longitude: longitude,
                address: address
            )

        return address
    }
}
