import Foundation

struct Book: Identifiable, Codable {

    let id: UUID

    let source: Location

    let destination: Location

    let price: Double

    init(
        id: UUID = UUID(),
        source: Location,
        destination: Location,
        price: Double
    ) {
        self.id = id
        self.source = source
        self.destination = destination
        self.price = price
    }
}

