import Foundation
import SwiftUI
import CoreLocation
import Combine

// MARK: - Supporting types

enum LocationSlot: Hashable {
    case a, b
}

enum AppScreen: Hashable {
    case nickname(slot: LocationSlot)      // Screen 2
    case bookResult                        // Screen 3
    case history                           // Screen 4
    case cachedLocations(slot: LocationSlot) // Screen 5
}

// MARK: - ViewModel

@MainActor
final class MapViewModel: ObservableObject {

    // MARK: Navigation
    @Published var navPath = NavigationPath()

    // MARK: Map state
    @Published var currentAQI: Int = 0
    @Published var locationA: Location?
    @Published var locationB: Location?
    @Published var bookingState: BookingState = .setA
    @Published var isLoading = false
    @Published var errorMessage: String?

    // MARK: Screen data
    @Published var currentBook: Book?        // Screen 3 – POST result
    @Published var historyBooks: [Book] = [] // Screen 4 – GET result
    @Published var cachedLocations: [Location] = [] // Screen 5

    // MARK: Nickname editing
    @Published var nicknameInput = ""

    // MARK: Use cases
    private let fetchAQIUseCase: FetchAQIUseCase
    private let reverseGeocodeUseCase: ReverseGeocodeUseCase
    private let createBookUseCase: CreateBookUseCase
    private let historyUseCase: GetBookingHistoryUseCase

    private var aqiTask: Task<Void, Never>?

    init(
        fetchAQIUseCase: FetchAQIUseCase,
        reverseGeocodeUseCase: ReverseGeocodeUseCase,
        createBookUseCase: CreateBookUseCase,
        historyUseCase: GetBookingHistoryUseCase
    ) {
        self.fetchAQIUseCase = fetchAQIUseCase
        self.reverseGeocodeUseCase = reverseGeocodeUseCase
        self.createBookUseCase = createBookUseCase
        self.historyUseCase = historyUseCase
    }

    // MARK: - Background AQI refresh (debounced, silent)
    func updateAQI(
        latitude: Double,
        longitude: Double
    ) {
        aqiTask?.cancel()
        aqiTask = Task {
            do {
                try await Task.sleep(for: .milliseconds(500))
                let result = try await fetchAQIUseCase.execute(
                    latitude: latitude,
                    longitude: longitude
                )
                guard !Task.isCancelled else { return }
                currentAQI = result
            } catch is CancellationError {
            } catch {
                guard !Task.isCancelled else { return }
                print("[AQI] \(error)")
            }
        }
    }

    // MARK: - Screen 1: V button ("Set A" / "Set B" / "Book")
    func vButtonTapped(
        latitude: Double,
        longitude: Double
    ) {
        switch bookingState {
        case .setA, .setB:
            fetchAndSetLocation(latitude: latitude, longitude: longitude)
        case .book:
            createBooking()
        }
    }

    // MARK: Fetch address + AQI → store location
    private func fetchAndSetLocation(
        latitude: Double,
        longitude: Double
    ) {
        Task {
            isLoading = true
            errorMessage = nil
            defer { isLoading = false }

            do {
                let address = try await reverseGeocodeUseCase.execute(
                    latitude: latitude,
                    longitude: longitude
                )
                let aqi = (try? await fetchAQIUseCase.execute(
                    latitude: latitude,
                    longitude: longitude
                )) ?? 0

                let location = Location(
                    latitude: latitude,
                    longitude: longitude,
                    address: address,
                    aqi: aqi
                )

                // Persist for Screen 5
                await SavedLocationCache.shared.save(location)

                // Store location, advance state, then navigate to NicknameView (Screen 2)
                switch bookingState {
                case .setA:
                    locationA = location
                    bookingState = .setB
                    nicknameInput = ""
                    navPath.append(AppScreen.nickname(slot: .a))
                case .setB:
                    locationB = location
                    bookingState = .book
                    nicknameInput = ""
                    navPath.append(AppScreen.nickname(slot: .b))
                case .book:
                    break
                }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Screen 1: Label tapped
    func labelTapped(slot: LocationSlot) {
        switch slot {
        case .a:
            if locationA != nil {
                // Location set → edit nickname (Screen 2)
                nicknameInput = locationA?.nickname ?? ""
                navPath.append(AppScreen.nickname(slot: .a))
            } else {
                // Not set → pick from cache (Screen 5)
                Task { cachedLocations = await SavedLocationCache.shared.allLocations() }
                navPath.append(AppScreen.cachedLocations(slot: .a))
            }
        case .b:
            if locationB != nil {
                nicknameInput = locationB?.nickname ?? ""
                navPath.append(AppScreen.nickname(slot: .b))
            } else {
                Task { cachedLocations = await SavedLocationCache.shared.allLocations() }
                navPath.append(AppScreen.cachedLocations(slot: .b))
            }
        }
    }

    // MARK: - Screen 2: Confirm nickname
    func confirmNickname(for slot: LocationSlot) {
        let trimmed = String(
            nicknameInput
                .trimmingCharacters(in: .whitespaces)
                .prefix(Constants.maxNicknameLength)
        )
        switch slot {
        case .a: if !trimmed.isEmpty { locationA?.nickname = trimmed }
        case .b: if !trimmed.isEmpty { locationB?.nickname = trimmed }
        }
        nicknameInput = ""
        navPath.removeLast()
    }

    // MARK: - Screen 3: POST /books
    private func createBooking() {
        guard let a = locationA, let b = locationB else { return }
        Task {
            isLoading = true
            errorMessage = nil
            defer { isLoading = false }
            do {
                let book = try await createBookUseCase.execute(
                    source: a,
                    destination: b
                )
                currentBook = book
                navPath.append(AppScreen.bookResult)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // Back from Screen 3 → reset to initial map state
    func backFromBookResult() {
        navPath = NavigationPath()
        reset()
    }

    // MARK: - Screen 4: Load history and navigate
    func navigateToHistory() {
        Task {
            isLoading = true
            defer { isLoading = false }
            await fetchHistory()
            navPath.append(AppScreen.history)
        }
    }

    func refreshHistory() {
        Task { await fetchHistory() }
    }

    private func fetchHistory() async {
        let now = Date()
        let cal = Calendar.current
        let year = cal.component(.year, from: now)
        let month = cal.component(.month, from: now)
        do {
            historyBooks = try await historyUseCase.execute(year: year, month: month)
        } catch {
            print("[History] \(error)")
        }
    }

    // Screen 4: Tap booking → prefill map and go back to Screen 1
    func prefillFromBooking(_ book: Book) {
        locationA = book.source
        locationB = book.destination
        bookingState = .book
        navPath = NavigationPath()

        // Re-fetch AQI for both saved positions in background
        Task {
            async let aqiA = fetchAQIUseCase.execute(
                latitude: book.source.latitude,
                longitude: book.source.longitude
            )
            async let aqiB = fetchAQIUseCase.execute(
                latitude: book.destination.latitude,
                longitude: book.destination.longitude
            )
            if let a = try? await aqiA { locationA?.aqi = a }
            if let b = try? await aqiB { locationB?.aqi = b }
        }
    }

    // MARK: - Screen 5: Select from cache
    func selectCachedLocation(
        _ location: Location,
        for slot: LocationSlot
    ) {
        switch slot {
        case .a: locationA = location
        case .b: locationB = location
        }
        // Derive new bookingState
        if locationA == nil {
            bookingState = .setA
        } else if locationB == nil {
            bookingState = .setB
        } else {
            bookingState = .book
        }
        navPath.removeLast()
    }

    // MARK: - Reset
    func reset() {
        aqiTask?.cancel()
        locationA = nil
        locationB = nil
        bookingState = .setA
        errorMessage = nil
        currentBook = nil
        nicknameInput = ""
    }

    deinit { aqiTask?.cancel() }
}
