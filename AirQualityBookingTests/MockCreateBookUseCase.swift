import XCTest
import SwiftUI
@testable import AirQualityBooking

final class MockCreateBookUseCase: CreateBookUseCase {
    var stubbedBook: Book?
    var shouldFail = false
    var callCount = 0
    var capturedSource: Location?
    var capturedDestination: Location?

    func execute(source: Location, destination: Location) async throws -> Book {
        callCount += 1
        capturedSource = source
        capturedDestination = destination
        if shouldFail { throw URLError(.badServerResponse) }
        return stubbedBook ?? Book(source: source, destination: destination, price: 10000)
    }
}


