import Foundation

struct ReverseGeocodeDTO: Codable {
    let localityInfo: LocalityInfoDTO
}

struct LocalityInfoDTO: Codable {
    let administrative: [AdministrativeDTO]
}

struct AdministrativeDTO: Codable {
    let name: String
    let order: Int
}

