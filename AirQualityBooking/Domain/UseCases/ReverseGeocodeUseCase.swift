import Foundation

protocol ReverseGeocodeUseCase {

    func execute(
        latitude: Double,
        longitude: Double
    ) async throws -> String
}

