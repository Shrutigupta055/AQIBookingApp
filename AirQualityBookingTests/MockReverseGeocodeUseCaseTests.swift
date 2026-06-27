import XCTest
import SwiftUI
@testable import AirQualityBooking


final class MockReverseGeocodeUseCase: ReverseGeocodeUseCase {
    var stubbedAddress = "Mock Street 1"
    var shouldFail = false
    var callCount = 0

    func execute(latitude: Double, longitude: Double) async throws -> String {
        callCount += 1
        if shouldFail { throw URLError(.badServerResponse) }
        return stubbedAddress
    }
}

