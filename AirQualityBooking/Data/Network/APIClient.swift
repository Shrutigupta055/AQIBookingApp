import Foundation
import Alamofire

protocol APIClientProtocol {

    func request<T: Decodable>(
        endpoint: Endpoint
    ) async throws -> T
}

final class APIClient: APIClientProtocol {

    func request<T: Decodable>(
        endpoint: Endpoint
    ) async throws -> T {

        let result = try await AF
            .request(endpoint.url)
            .validate()
            .serializingDecodable(T.self)
            .value

        return result
    }
}

