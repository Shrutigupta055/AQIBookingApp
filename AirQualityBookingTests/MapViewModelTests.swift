import XCTest
import SwiftUI
@testable import AirQualityBooking

// MARK: - MapViewModel Tests

@MainActor
final class MapViewModelTests: XCTestCase {

    var fetchAQI: MockFetchAQIUseCase!
    var reverseGeocode: MockReverseGeocodeUseCase!
    var createBook: MockCreateBookUseCase!
    var historyUseCase: MockGetBookingHistoryUseCase!
    var sut: MapViewModel!

    override func setUp() async throws {
        fetchAQI      = MockFetchAQIUseCase()
        reverseGeocode = MockReverseGeocodeUseCase()
        createBook    = MockCreateBookUseCase()
        historyUseCase = MockGetBookingHistoryUseCase()
        sut = MapViewModel(
            fetchAQIUseCase: fetchAQI,
            reverseGeocodeUseCase: reverseGeocode,
            createBookUseCase: createBook,
            historyUseCase: historyUseCase
        )
    }

    override func tearDown() async throws {
        sut = nil
    }

    // MARK: - Initial state

    func test_initialState_isCorrect() {
        XCTAssertNil(sut.locationA)
        XCTAssertNil(sut.locationB)
        XCTAssertEqual(sut.bookingState, .setA)
        XCTAssertEqual(sut.currentAQI, 0)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
        XCTAssertNil(sut.currentBook)
        XCTAssertTrue(sut.historyBooks.isEmpty)
        XCTAssertEqual(sut.nicknameInput, "")
        XCTAssertTrue(sut.navPath.isEmpty)
    }

    // MARK: - reset()

    func test_reset_clearsAllState() {
        sut.locationA    = .mock()
        sut.locationB    = .mock()
        sut.bookingState = .book
        sut.errorMessage = "oops"
        sut.currentBook  = Book(source: .mock(), destination: .mock(), price: 1000)
        sut.nicknameInput = "hello"

        sut.reset()

        XCTAssertNil(sut.locationA)
        XCTAssertNil(sut.locationB)
        XCTAssertEqual(sut.bookingState, .setA)
        XCTAssertNil(sut.errorMessage)
        XCTAssertNil(sut.currentBook)
        XCTAssertEqual(sut.nicknameInput, "")
    }

    // MARK: - confirmNickname()

    func test_confirmNickname_setsNicknameForSlotA() {
        sut.locationA = .mock()
        sut.locationB = .mock()
        sut.bookingState = .book
        sut.navPath.append(AppScreen.nickname(slot: .a))
        sut.nicknameInput = "Home"

        sut.confirmNickname(for: .a)

        XCTAssertEqual(sut.locationA?.nickname, "Home")
        XCTAssertEqual(sut.nicknameInput, "")
        XCTAssertTrue(sut.navPath.isEmpty)
    }

    func test_confirmNickname_setsNicknameForSlotB() {
        sut.locationA = .mock()
        sut.locationB = .mock()
        sut.navPath.append(AppScreen.nickname(slot: .b))
        sut.nicknameInput = "Office"

        sut.confirmNickname(for: .b)

        XCTAssertEqual(sut.locationB?.nickname, "Office")
        XCTAssertEqual(sut.nicknameInput, "")
        XCTAssertTrue(sut.navPath.isEmpty)
    }

    func test_confirmNickname_whitespaceOnly_doesNotSetNickname() {
        sut.locationA = .mock()
        sut.navPath.append(AppScreen.nickname(slot: .a))
        sut.nicknameInput = "   "

        sut.confirmNickname(for: .a)

        XCTAssertNil(sut.locationA?.nickname)
    }

    func test_confirmNickname_empty_doesNotSetNickname() {
        sut.locationA = .mock()
        sut.navPath.append(AppScreen.nickname(slot: .a))
        sut.nicknameInput = ""

        sut.confirmNickname(for: .a)

        XCTAssertNil(sut.locationA?.nickname)
    }

    func test_confirmNickname_truncatesInputAt20Chars() {
        sut.locationA = .mock()
        sut.navPath.append(AppScreen.nickname(slot: .a))
        sut.nicknameInput = String(repeating: "A", count: 30)   // 30 chars

        sut.confirmNickname(for: .a)

        XCTAssertEqual(sut.locationA?.nickname?.count, 20)
    }

    func test_confirmNickname_popsNavigation() {
        sut.locationA = .mock()
        sut.navPath.append(AppScreen.nickname(slot: .a))
        XCTAssertEqual(sut.navPath.count, 1)

        sut.nicknameInput = "Test"
        sut.confirmNickname(for: .a)

        XCTAssertTrue(sut.navPath.isEmpty)
    }

    // MARK: - labelTapped()

    func test_labelTapped_a_locationNil_navigatesToCachedLocations() {
        XCTAssertNil(sut.locationA)

        sut.labelTapped(slot: .a)

        XCTAssertEqual(sut.navPath.count, 1)
    }

    func test_labelTapped_a_locationSet_navigatesToNickname() {
        sut.locationA = .mock()

        sut.labelTapped(slot: .a)

        XCTAssertEqual(sut.navPath.count, 1)
    }

    func test_labelTapped_a_locationHasNickname_prefillsInput() {
        sut.locationA = .mock(nickname: "Home")

        sut.labelTapped(slot: .a)

        XCTAssertEqual(sut.nicknameInput, "Home")
    }

    func test_labelTapped_a_locationNoNickname_inputIsEmpty() {
        sut.locationA = .mock(nickname: nil)

        sut.labelTapped(slot: .a)

        XCTAssertEqual(sut.nicknameInput, "")
    }

    func test_labelTapped_b_locationNil_navigatesToCachedLocations() {
        XCTAssertNil(sut.locationB)

        sut.labelTapped(slot: .b)

        XCTAssertEqual(sut.navPath.count, 1)
    }

    func test_labelTapped_b_locationHasNickname_prefillsInput() {
        sut.locationB = .mock(nickname: "Office")

        sut.labelTapped(slot: .b)

        XCTAssertEqual(sut.nicknameInput, "Office")
    }

    // MARK: - selectCachedLocation()

    func test_selectCachedLocation_a_setsLocationA_stateSetB() {
        sut.navPath.append(AppScreen.cachedLocations(slot: .a))
        let loc = Location.mock(address: "Cached A")

        sut.selectCachedLocation(loc, for: .a)

        XCTAssertEqual(sut.locationA?.address, "Cached A")
        XCTAssertEqual(sut.bookingState, .setB)
        XCTAssertTrue(sut.navPath.isEmpty)
    }

    func test_selectCachedLocation_b_withBothLocations_stateBook() {
        sut.locationA = .mock()
        sut.navPath.append(AppScreen.cachedLocations(slot: .b))
        let loc = Location.mock(address: "Cached B")

        sut.selectCachedLocation(loc, for: .b)

        XCTAssertEqual(sut.locationB?.address, "Cached B")
        XCTAssertEqual(sut.bookingState, .book)
    }

    func test_selectCachedLocation_b_withANil_stateSetA() {
        // A not set, only B selected → A still nil → .setA
        sut.navPath.append(AppScreen.cachedLocations(slot: .b))

        sut.selectCachedLocation(.mock(), for: .b)

        XCTAssertNil(sut.locationA)
        XCTAssertEqual(sut.bookingState, .setA)
    }

    func test_selectCachedLocation_popsNavigation() {
        sut.navPath.append(AppScreen.cachedLocations(slot: .a))
        XCTAssertEqual(sut.navPath.count, 1)

        sut.selectCachedLocation(.mock(), for: .a)

        XCTAssertTrue(sut.navPath.isEmpty)
    }

    // MARK: - prefillFromBooking()

    func test_prefillFromBooking_setsLocationsAndBookingState() {
        let book = Book(
            source: .mock(address: "Start"),
            destination: .mock(address: "End"),
            price: 5000
        )

        sut.prefillFromBooking(book)

        XCTAssertEqual(sut.locationA?.address, "Start")
        XCTAssertEqual(sut.locationB?.address, "End")
        XCTAssertEqual(sut.bookingState, .book)
    }

    func test_prefillFromBooking_resetsNavPath() {
        sut.navPath.append(AppScreen.history)
        let book = Book(source: .mock(), destination: .mock(), price: 100)

        sut.prefillFromBooking(book)

        XCTAssertTrue(sut.navPath.isEmpty)
    }

    // MARK: - backFromBookResult()

    func test_backFromBookResult_resetsAllStateAndNav() {
        sut.locationA    = .mock()
        sut.locationB    = .mock()
        sut.currentBook  = Book(source: .mock(), destination: .mock(), price: 100)
        sut.bookingState = .book
        sut.errorMessage = "error"
        sut.navPath.append(AppScreen.bookResult)

        sut.backFromBookResult()

        XCTAssertNil(sut.locationA)
        XCTAssertNil(sut.locationB)
        XCTAssertNil(sut.currentBook)
        XCTAssertNil(sut.errorMessage)
        XCTAssertEqual(sut.bookingState, .setA)
        XCTAssertTrue(sut.navPath.isEmpty)
    }

    // MARK: - vButtonTapped → fetchAndSetLocation (async)

    func test_vButtonTapped_setA_setsLocationA_andAdvancesToSetB() async throws {
        reverseGeocode.stubbedAddress = "Test Street"
        fetchAQI.stubbedResult = 35

        sut.vButtonTapped(latitude: 37.5, longitude: 127.0)
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertEqual(sut.locationA?.address, "Test Street")
        XCTAssertEqual(sut.locationA?.aqi, 35)
        XCTAssertEqual(sut.locationA?.latitude, 37.5)
        XCTAssertEqual(sut.locationA?.longitude, 127.0)
        XCTAssertEqual(sut.bookingState, .setB)
        XCTAssertFalse(sut.isLoading)
    }

    func test_vButtonTapped_setB_setsLocationB_andAdvancesToBook() async throws {
        sut.locationA = .mock()
        sut.bookingState = .setB
        reverseGeocode.stubbedAddress = "Office Road"
        fetchAQI.stubbedResult = 60

        sut.vButtonTapped(latitude: 36.0, longitude: 128.0)
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertEqual(sut.locationB?.address, "Office Road")
        XCTAssertEqual(sut.locationB?.aqi, 60)
        XCTAssertEqual(sut.bookingState, .book)
        XCTAssertFalse(sut.isLoading)
    }

    func test_vButtonTapped_setA_navigatesToNicknameScreen() async throws {
        reverseGeocode.stubbedAddress = "Addr"

        sut.vButtonTapped(latitude: 1, longitude: 2)
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertEqual(sut.navPath.count, 1)
    }

    func test_vButtonTapped_setA_clearsNicknameInput() async throws {
        reverseGeocode.stubbedAddress = "Addr"
        sut.nicknameInput = "old"

        sut.vButtonTapped(latitude: 1, longitude: 2)
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertEqual(sut.nicknameInput, "")
    }

    func test_vButtonTapped_reverseGeocodeFails_setsErrorMessage() async throws {
        reverseGeocode.shouldFail = true

        sut.vButtonTapped(latitude: 37.5, longitude: 127.0)
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertNotNil(sut.errorMessage)
        XCTAssertNil(sut.locationA)
        XCTAssertEqual(sut.bookingState, .setA)   // unchanged
        XCTAssertFalse(sut.isLoading)
    }

    func test_vButtonTapped_aqiFails_stillSetsLocationWithAqiZero() async throws {
        reverseGeocode.stubbedAddress = "Good Street"
        fetchAQI.shouldFail = true     // AQI failure is non-fatal (try?)

        sut.vButtonTapped(latitude: 1, longitude: 2)
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertEqual(sut.locationA?.address, "Good Street")
        XCTAssertEqual(sut.locationA?.aqi, 0)     // defaults to 0 on failure
    }

    // MARK: - vButtonTapped → createBooking (async)

    func test_vButtonTapped_book_callsCreateBookUseCase() async throws {
        sut.locationA = .mock(address: "Start")
        sut.locationB = .mock(address: "End")
        sut.bookingState = .book

        sut.vButtonTapped(latitude: 0, longitude: 0)
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertEqual(createBook.callCount, 1)
    }

    func test_vButtonTapped_book_setsCurrentBook() async throws {
        sut.locationA = .mock()
        sut.locationB = .mock()
        sut.bookingState = .book

        sut.vButtonTapped(latitude: 0, longitude: 0)
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertNotNil(sut.currentBook)
        XCTAssertEqual(sut.currentBook?.price, 10000)
        XCTAssertFalse(sut.isLoading)
    }

    func test_vButtonTapped_book_navigatesToBookResult() async throws {
        sut.locationA = .mock()
        sut.locationB = .mock()
        sut.bookingState = .book

        sut.vButtonTapped(latitude: 0, longitude: 0)
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertEqual(sut.navPath.count, 1)
    }

    func test_vButtonTapped_book_passesBothLocationsToUseCase() async throws {
        let locA = Location.mock(address: "Start Point", aqi: 10)
        let locB = Location.mock(address: "End Point",   aqi: 20)
        sut.locationA = locA
        sut.locationB = locB
        sut.bookingState = .book

        sut.vButtonTapped(latitude: 0, longitude: 0)
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertEqual(createBook.capturedSource?.address,      "Start Point")
        XCTAssertEqual(createBook.capturedDestination?.address, "End Point")
    }

    func test_vButtonTapped_book_failure_setsErrorMessage() async throws {
        sut.locationA = .mock()
        sut.locationB = .mock()
        sut.bookingState = .book
        createBook.shouldFail = true

        sut.vButtonTapped(latitude: 0, longitude: 0)
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertNotNil(sut.errorMessage)
        XCTAssertNil(sut.currentBook)
        XCTAssertFalse(sut.isLoading)
    }

    func test_vButtonTapped_book_withNilLocations_doesNotCallUseCase() async throws {
        sut.bookingState = .book   // A and B are nil

        sut.vButtonTapped(latitude: 0, longitude: 0)
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertEqual(createBook.callCount, 0)
    }

    // MARK: - updateAQI (async / debounced)

    func test_updateAQI_updatesCurrentAQI() async throws {
        fetchAQI.stubbedResult = 99

        sut.updateAQI(latitude: 37.5, longitude: 127.0)

        // Wait past the 500 ms debounce
        try await Task.sleep(for: .milliseconds(800))

        XCTAssertEqual(sut.currentAQI, 99)
    }

    func test_updateAQI_debounce_onlyLastCallWins() async throws {
        fetchAQI.stubbedResult = 10
        sut.updateAQI(latitude: 1, longitude: 1)

        // Immediately fire a second call, which should cancel the first
        fetchAQI.stubbedResult = 55
        sut.updateAQI(latitude: 2, longitude: 2)

        try await Task.sleep(for: .milliseconds(800))

        XCTAssertEqual(sut.currentAQI, 55)
    }

    func test_updateAQI_failure_doesNotUpdateAQI() async throws {
        fetchAQI.shouldFail = true

        sut.updateAQI(latitude: 1, longitude: 1)
        try await Task.sleep(for: .milliseconds(800))

        XCTAssertEqual(sut.currentAQI, 0)   // stays at initial value
    }

    // MARK: - navigateToHistory / refreshHistory (async)

    func test_navigateToHistory_loadsHistoryBooks() async throws {
        let book = Book(source: .mock(), destination: .mock(), price: 9999)
        historyUseCase.stubbedBooks = [book]

        sut.navigateToHistory()
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertEqual(historyUseCase.callCount, 1)
        XCTAssertEqual(sut.historyBooks.count, 1)
        XCTAssertEqual(sut.historyBooks.first?.price, 9999)
        XCTAssertFalse(sut.isLoading)
    }

    func test_navigateToHistory_navigatesToHistoryScreen() async throws {
        sut.navigateToHistory()
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertEqual(sut.navPath.count, 1)
    }

    func test_navigateToHistory_emptyWhenNoBooksExist() async throws {
        historyUseCase.stubbedBooks = []

        sut.navigateToHistory()
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertTrue(sut.historyBooks.isEmpty)
    }

    func test_refreshHistory_updatesHistoryBooks() async throws {
        let book = Book(source: .mock(), destination: .mock(), price: 500)
        historyUseCase.stubbedBooks = [book]

        sut.refreshHistory()
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertEqual(sut.historyBooks.count, 1)
        XCTAssertEqual(sut.historyBooks.first?.price, 500)
    }

    func test_refreshHistory_doesNotNavigate() async throws {
        sut.refreshHistory()
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertTrue(sut.navPath.isEmpty)
    }
}

// MARK: - Convenience factory

private extension Location {
    static func mock(
        latitude: Double = 37.5,
        longitude: Double = 127.0,
        address: String = "Mock Address",
        nickname: String? = nil,
        aqi: Int = 50
    ) -> Location {
        Location(
            latitude: latitude,
            longitude: longitude,
            address: address,
            nickname: nickname,
            aqi: aqi
        )
    }
}
