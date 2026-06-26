import Foundation

struct AQIResponseDTO: Codable {
    let status: String
    let data: AQIDataDTO
}

struct AQIDataDTO: Codable {
    let aqi: Int
}

