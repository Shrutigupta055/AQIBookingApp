import Foundation

final class MockBookService: BookService {

    private var books: [BookResponseDTO] = []

    func createBook(
        request: BookRequestDTO
    ) async throws -> BookResponseDTO {

        let response = BookResponseDTO(
            a: request.a,
            b: request.b,
            price: Constants.mockPrice
        )

        books.append(response)

        return response
    }

    func fetchBooks(
        year: Int,
        month: Int
    ) async throws -> [BookResponseDTO] {

        books
    }
}

