import Foundation

extension Location {

    func toDTO() -> LocationDTO {

        LocationDTO(
            latitude: latitude,
            longitude: longitude,
            aqi: aqi,
            name: nickname ?? address
        )
    }
}

extension BookResponseDTO {

    func toDomain() -> Book {

        let source = Location(
            latitude: a.latitude,
            longitude: a.longitude,
            address: a.name,
            aqi: aqiSafe(a.aqi)
        )

        let destination = Location(
            latitude: b.latitude,
            longitude: b.longitude,
            address: b.name,
            aqi: aqiSafe(b.aqi)
        )

        return Book(
            id: id,
            source: source,
            destination: destination,
            price: price
        )
    }

    private func aqiSafe(_ value: Int) -> Int {
        value
    }
}

