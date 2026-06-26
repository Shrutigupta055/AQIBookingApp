import Foundation

protocol CreateBookUseCase {

    func execute(
        source: Location,
        destination: Location
    ) async throws -> Book
}

