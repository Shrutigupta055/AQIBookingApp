import Foundation

actor MockBookService: BookService {

    // Pre-seeded data so the history screen shows results immediately
    private var books: [BookResponseDTO] = [
        BookResponseDTO(
            id: UUID(uuidString: "11111111-0000-0000-0000-000000000001")!,
            a: LocationDTO(latitude: 36.564, longitude: 127.001, aqi: 30, name: "서울 A 위치"),
            b: LocationDTO(latitude: 36.567, longitude: 127.000, aqi: 40, name: "서울 B 위치"),
            price: 10000
        ),
        BookResponseDTO(
            id: UUID(uuidString: "11111111-0000-0000-0000-000000000002")!,
            a: LocationDTO(latitude: 36.577, longitude: 127.033, aqi: 50, name: "서울 C 위치"),
            b: LocationDTO(latitude: 36.567, longitude: 127.000, aqi: 60, name: "서울 D 위치"),
            price: 20000
        )
    ]

    // MARK: POST /books
    func createBook(
        request: BookRequestDTO
    ) async throws -> BookResponseDTO {

        let response = BookResponseDTO(
            id: UUID(),              // server-generated id
            a: request.a,
            b: request.b,
            price: Constants.mockPrice
        )

        books.append(response)
        return response
    }

    // MARK: GET /books
    func fetchBooks(
        year: Int,
        month: Int
    ) async throws -> [BookResponseDTO] {
        books
    }
}
