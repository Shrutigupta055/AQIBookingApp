import Foundation

final class BookRepositoryImpl:
BookRepository {

    private let service: BookService

    init(service: BookService) {
        self.service = service
    }

    func createBook(
        source: Location,
        destination: Location
    ) async throws -> Book {

        let request = BookRequestDTO(
            a: source.toDTO(),
            b: destination.toDTO()
        )

        let response =
            try await service.createBook(
                request: request
            )

        return response.toDomain()
    }

    func fetchHistory(
        year: Int,
        month: Int
    ) async throws -> [Book] {

        let result =
        try await service.fetchBooks(
            year: year,
            month: month
        )

        return result.map {
            $0.toDomain()
        }
    }
}

