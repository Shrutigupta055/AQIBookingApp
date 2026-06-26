import Foundation

enum Endpoint {

    case airQuality(
        latitude: Double,
        longitude: Double
    )

    case reverseGeocode(
        latitude: Double,
        longitude: Double
    )

    var url: String {

        switch self {

        case let .airQuality(lat, lon):

            return """
            https://api.waqi.info/feed/geo:\(lat);\(lon)/?token=\(Constants.aqiToken)
            """

        case let .reverseGeocode(lat, lon):

            return """
            https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=\(lat)&longitude=\(lon)&localityLanguage=en
            """
        }
    }
}

