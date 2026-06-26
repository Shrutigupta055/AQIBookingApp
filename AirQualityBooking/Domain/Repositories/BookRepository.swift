import Foundation

protocol BookRepository {

    func createBook(
        source: Location,
        destination: Location
    ) async throws -> Book

    func fetchHistory(
        year: Int,
        month: Int
    ) async throws -> [Book]
}

