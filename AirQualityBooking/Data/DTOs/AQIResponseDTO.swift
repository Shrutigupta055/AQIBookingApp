import Foundation

struct AQIResponseDTO: Codable {
    let status: String
    let data: AQIDataDTO?

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        status = try container.decode(String.self, forKey: .status)
        data = try? container.decode(AQIDataDTO.self, forKey: .data)
    }

    private enum CodingKeys: String, CodingKey {
        case status, data
    }
}

struct AQIDataDTO: Codable {
    let aqi: Int
}
