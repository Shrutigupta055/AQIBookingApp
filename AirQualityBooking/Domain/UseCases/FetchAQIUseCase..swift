import Foundation

protocol FetchAQIUseCase {

    func execute(
        latitude: Double,
        longitude: Double
    ) async throws -> Int
}

