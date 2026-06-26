import Foundation

struct Location: Identifiable, Codable, Equatable {

    let id: UUID
    let latitude: Double
    let longitude: Double

    let address: String

    var nickname: String?

    let aqi: Int

    init(
        id: UUID = UUID(),
        latitude: Double,
        longitude: Double,
        address: String,
        nickname: String? = nil,
        aqi: Int
    ) {
        self.id = id
        self.latitude = latitude
        self.longitude = longitude
        self.address = address
        self.nickname = nickname
        self.aqi = aqi
    }
}
