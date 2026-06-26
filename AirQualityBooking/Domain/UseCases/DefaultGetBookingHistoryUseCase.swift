import Foundation

final class DefaultGetBookingHistoryUseCase:
GetBookingHistoryUseCase {

    private let repository: BookRepository

    init(repository: BookRepository) {
        self.repository = repository
    }

    func execute(
        year: Int,
        month: Int
    ) async throws -> [Book] {

        try await repository.fetchHistory(
            year: year,
            month: month
        )
    }
}

