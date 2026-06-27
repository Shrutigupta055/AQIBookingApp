import Foundation

protocol BookService {

    func createBook(
        request: BookRequestDTO
    ) async throws -> BookResponseDTO

    func fetchBooks(
        year: Int,
        month: Int
    ) async throws -> [BookResponseDTO]
}

