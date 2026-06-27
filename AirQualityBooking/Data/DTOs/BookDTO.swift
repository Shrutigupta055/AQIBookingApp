import Foundation

struct BookRequestDTO: Codable {
    let a: LocationDTO
    let b: LocationDTO
}

struct BookResponseDTO: Codable {
    let id: UUID
    let a: LocationDTO
    let b: LocationDTO
    let price: Double
}

struct LocationDTO: Codable {
    let latitude: Double
    let longitude: Double
    let aqi: Int
    let name: String
}
