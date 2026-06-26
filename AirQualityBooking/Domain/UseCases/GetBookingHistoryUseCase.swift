import Foundation

protocol GetBookingHistoryUseCase {

    func execute(
        year: Int,
        month: Int
    ) async throws -> [Book]
}

