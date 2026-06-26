import Foundation

final class LocationCacheManager {

    static let shared = LocationCacheManager()

    private init() {}

    private var cache: [String: String] = [:]

    func save(
        latitude: Double,
        longitude: Double,
        address: String
    ) {

        cache[key(
            latitude: latitude,
            longitude: longitude
        )] = address
    }

    func get(
        latitude: Double,
        longitude: Double
    ) -> String? {

        cache[key(
            latitude: latitude,
            longitude: longitude
        )]
    }

    private func key(
        latitude: Double,
        longitude: Double
    ) -> String {

        "\(latitude.rounded3())_\(longitude.rounded3())"
    }
}

