import XCTest
import SwiftUI
@testable import AirQualityBooking


final class MockGetBookingHistoryUseCase: GetBookingHistoryUseCase {
    var stubbedBooks: [Book] = []
    var shouldFail = false
    var callCount = 0

    func execute(year: Int, month: Int) async throws -> [Book] {
        callCount += 1
        if shouldFail { throw URLError(.badServerResponse) }
        return stubbedBooks
    }
}
