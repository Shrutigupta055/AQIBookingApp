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
            aqi: a.aqi
        )

        let destination = Location(
            latitude: b.latitude,
            longitude: b.longitude,
            address: b.name,
            aqi:  b.aqi
        )

        return Book(
            id: id,
            source: source,
            destination: destination,
            price: price
        )
    }
}

