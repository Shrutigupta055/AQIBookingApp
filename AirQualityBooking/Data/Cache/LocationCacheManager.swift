import Foundation

// MARK: - Reverse-geocode address cache (keyed by rounded coordinates)
actor LocationCacheManager {

    static let shared = LocationCacheManager()

    private var cache: [String: String] = [:]

    private init() {}

    func save(
        latitude: Double,
        longitude: Double,
        address: String
    ) {
        cache[key(latitude: latitude, longitude: longitude)] = address
    }

    func get(
        latitude: Double,
        longitude: Double
    ) -> String? {

        cache[key(latitude: latitude, longitude: longitude)]
    }

    private func key(
        latitude: Double,
        longitude: Double
    ) -> String {

        "\(latitude.rounded3())_\(longitude.rounded3())"
    }
}

// MARK: - Full Location object cache (used by Screen 5 – Cached Locations)
actor SavedLocationCache {

    static let shared = SavedLocationCache()

    private var locations: [String: Location] = [:]

    private init() {}

    func save(_ location: Location) {

        let key = "\(location.latitude.rounded3())_\(location.longitude.rounded3())"
        locations[key] = location
    }

    func allLocations() -> [Location] {

        Array(locations.values)
            .sorted { $0.address < $1.address }
    }
}
