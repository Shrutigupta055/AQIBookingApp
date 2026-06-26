import Foundation

final class DefaultCreateBookUseCase: CreateBookUseCase {

    private let repository: BookRepository

    init(repository: BookRepository) {
        self.repository = repository
    }

    func execute(
        source: Location,
        destination: Location
    ) async throws -> Book {

        try await repository.createBook(
            source: source,
            destination: destination
        )
    }
}

