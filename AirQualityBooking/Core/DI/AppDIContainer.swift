import Foundation

final class AppDIContainer {

    lazy var apiClient: APIClientProtocol =
        APIClient()

    lazy var bookService: BookService =
        MockBookService()

    lazy var airQualityRepository:
    AirQualityRepository =
        AirQualityRepositoryImpl(
            apiClient: apiClient
        )

    lazy var locationRepository:
    LocationRepository =
        LocationRepositoryImpl(
            apiClient: apiClient
        )

    lazy var bookRepository:
    BookRepository =
        BookRepositoryImpl(
            service: bookService
        )

    lazy var fetchAQIUseCase =
        DefaultFetchAQIUseCase(
            repository: airQualityRepository
        )

    lazy var reverseGeocodeUseCase =
        DefaultReverseGeocodeUseCase(
            repository: locationRepository
        )

    lazy var createBookUseCase =
        DefaultCreateBookUseCase(
            repository: bookRepository
        )

    lazy var historyUseCase =
        DefaultGetBookingHistoryUseCase(
            repository: bookRepository
        )
}

