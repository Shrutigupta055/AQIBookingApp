import XCTest
import SwiftUI
@testable import AirQualityBooking

// MARK: - Mock Use Cases

final class MockFetchAQIUseCase: FetchAQIUseCase {
    var stubbedResult: Int = 42
    var shouldFail = false
    var callCount = 0

    func execute(latitude: Double, longitude: Double) async throws -> Int {
        callCount += 1
        if shouldFail { throw URLError(.badServerResponse) }
        return stubbedResult
    }
}
