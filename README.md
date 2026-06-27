# AirQualityBooking — Complete Project Documentation

> iOS app built with SwiftUI + Clean Architecture that lets a user pick two locations on a map, see live Air Quality Index (AQI) data for each, assign nicknames, and create a booking between them.

---

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Folder Structure](#folder-structure)
3. [App Entry Point](#app-entry-point)
4. [Core Layer](#core-layer)
5. [Data Layer — Network](#data-layer--network)
6. [Data Layer — DTOs](#data-layer--dtos)
7. [Data Layer — Cache](#data-layer--cache)
8. [Data Layer — Repository Implementations](#data-layer--repository-implementations)
9. [Domain Layer — Models](#domain-layer--models)
10. [Domain Layer — Repository Protocols](#domain-layer--repository-protocols)
11. [Domain Layer — Use Cases](#domain-layer--use-cases)
12. [Presentation Layer — ViewModel](#presentation-layer--viewmodel)
13. [Presentation Layer — Components](#presentation-layer--components)
14. [Presentation Layer — Screens](#presentation-layer--screens)
15. [Testing](#testing)
16. [End-to-End Data Flow](#end-to-end-data-flow)
17. [Key Design Decisions](#key-design-decisions)

---

## Architecture Overview

The app follows **Clean Architecture** split into three layers plus a Core layer:

```
┌─────────────────────────────────────────────┐
│              Presentation Layer             │
│     MapViewModel  +  SwiftUI Views          │
├─────────────────────────────────────────────┤
│               Domain Layer                  │
│   Models  •  Repository Protocols  •        │
│          Use Case Protocols + Impls         │
├─────────────────────────────────────────────┤
│                Data Layer                   │
│  Network  •  DTOs  •  Mappers  •  Cache  •  │
│          Repository Implementations         │
├─────────────────────────────────────────────┤
│                Core Layer                   │
│   DI Container  •  LocationManager  •       │
│          Constants  •  Extensions           │
└─────────────────────────────────────────────┘
```

**Rule:** Each layer only depends on the layer directly below it.  
The **Domain layer has zero imports** of UIKit, SwiftUI, Alamofire, or any external framework — making it fully unit-testable in isolation.

---

## Folder Structure

```
AirQualityBooking/
├── AirQualityBookingApp.swift      ← App entry point
├── AppDelegate.swift               ← UIKit lifecycle bridge
│
├── Core/
│   ├── DI/
│   │   └── AppDIContainer.swift   ← Manual dependency injection
│   ├── Extension/
│   │   └── Extensions.swift       ← Double.rounded3()
│   └── Utilities/
│       ├── Constants.swift        ← App-wide constants
│       └── LocationManager.swift  ← GPS wrapper
│
├── Data/
│   ├── Network/
│   │   ├── APIClient.swift        ← Generic Alamofire wrapper
│   │   ├── APIError.swift         ← Network error enum
│   │   └── Endpoint.swift         ← URL builder enum
│   ├── DTOs/
│   │   ├── AQIResponseDTO.swift   ← WAQI API response shape
│   │   ├── BookDTO.swift          ← Booking request/response shapes
│   │   ├── ReverseGeocodeDTO.swift← BigDataCloud response shape
│   │   └── Mapper/
│   │       └── Mappers.swift      ← DTO ↔ Domain conversions
│   ├── Cache/
│   │   └── LocationCacheManager.swift ← Two actor-based caches
│   └── Repository/
│       ├── AirQualityRepositoryImpl.swift
│       ├── LocationRepositoryImpl.swift
│       └── BookRepositoryImpl.swift
│
├── Domain/
│   ├── Model/
│   │   ├── Location.swift         ← Core domain entity
│   │   └── Book.swift             ← Booking domain entity
│   ├── Repositories/
│   │   ├── AirQualityRepository.swift  ← Protocol
│   │   ├── LocationRepository.swift    ← Protocol
│   │   └── BookRepository.swift        ← Protocol
│   └── UseCases/
│       ├── FetchAQIUseCase.swift           ← Protocol
│       ├── DefaultFetchAQIUseCase.swift    ← Implementation
│       ├── ReverseGeocodeUseCase.swift     ← Protocol
│       ├── DefaultReverseGeocodeUseCase.swift
│       ├── CreateBookUseCase.swift         ← Protocol
│       ├── DefaultCreateBookUseCase.swift
│       ├── GetBookingHistoryUseCase.swift  ← Protocol
│       └── DefaultGetBookingHistoryUseCase.swift
│
└── Presentation/
    ├── viewModels/
    │   └── MapViewModel.swift     ← Single ViewModel for all screens
    ├── Components/
    │   ├── BookingState.swift     ← State machine enum
    │   ├── AQIBadgeView.swift     ← Reusable AQI card
    │   ├── CenterMarkerView.swift ← Fixed map pin overlay
    │   ├── GoogleMapView.swift    ← MKMapView UIViewRepresentable
    │   └── Coordinator.swift     ← MKMapViewDelegate bridge
    └── Screens/
        ├── MapScreen.swift            ← Screen 1 (root)
        ├── NicknameView.swift         ← Screen 2
        ├── BookConfirmView.swift      ← Screen 3
        ├── HistoryScreen.swift        ← Screen 4
        └── CachedLocationsScreen.swift← Screen 5
```

---

## App Entry Point

### `AirQualityBookingApp.swift`

```swift
@main
struct AirQualityBookingApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    let container = AppDIContainer()

    var body: some Scene {
        WindowGroup {
            MapScreen(
                viewModel: MapViewModel(
                    fetchAQIUseCase: container.fetchAQIUseCase,
                    reverseGeocodeUseCase: container.reverseGeocodeUseCase,
                    createBookUseCase: container.createBookUseCase,
                    historyUseCase: container.historyUseCase
                )
            )
        }
    }
}
```

- Marked `@main` — this is the single entry point.
- Creates one `AppDIContainer` that builds and holds every dependency.
- Constructs `MapViewModel` by passing all 4 use cases from the container — this is **constructor injection**.
- Opens `MapScreen` as the root view.
- Bridges `AppDelegate` via `@UIApplicationDelegateAdaptor` for UIKit lifecycle support.

---

### `AppDelegate.swift`

A standard `UIApplicationDelegate`. Currently just returns `true` in `didFinishLaunchingWithOptions`. Acts as a placeholder for future lifecycle needs (e.g., push notifications, third-party SDK init).

---

## Core Layer

### `AppDIContainer.swift`

The **wiring file** for the entire app. Every property is `lazy` — created only on first access, not at startup.

```
Dependency chain:
─────────────────────────────────────────────────────
APIClient
  ├── AirQualityRepositoryImpl  ──►  DefaultFetchAQIUseCase
  └── LocationRepositoryImpl    ──►  DefaultReverseGeocodeUseCase

MockBookService
  └── BookRepositoryImpl
        ├── DefaultCreateBookUseCase
        └── DefaultGetBookingHistoryUseCase
─────────────────────────────────────────────────────
```

All repository variables are typed as **protocols** (e.g., `lazy var bookRepository: BookRepository = BookRepositoryImpl(...)`).  
This means swapping `MockBookService()` for a real `RealBookService()` is a **single line change** — nothing else in the codebase needs to change.

---

### `Constants.swift`

A namespace `enum` (cannot be instantiated) holding app-wide magic values:

| Constant | Value | Used By |
|---|---|---|
| `maxNicknameLength` | `20` | ViewModel + NicknameView |
| `mockPrice` | `10000.0` | MockBookService |
| `aqiToken` | WAQI API token string | Endpoint.swift |

---

### `LocationManager.swift`

Wraps `CLLocationManager` to publish the user's GPS coordinate to SwiftUI.

```swift
@MainActor
final class LocationManager: NSObject, ObservableObject {
    @Published var location: CLLocationCoordinate2D?
    ...
}
```

Key points:
- `@MainActor` ensures the `@Published var location` is always updated on the main thread.
- `requestPermission()` asks for "when in use" authorization and starts updates.
- The delegate callback `didUpdateLocations` is `nonisolated` because `CLLocationManager` calls it from a background thread, bypassing Swift actor isolation. It explicitly hops back to `@MainActor` via `Task { @MainActor in ... }`.

> **Interview point:** `nonisolated` + `Task { @MainActor in }` is the correct Swift Concurrency pattern for bridging ObjC delegate callbacks into actor-isolated code.

---

### `Extensions.swift`

Adds `rounded3()` to `Double`:

```swift
func rounded3() -> Double { (self * 1000).rounded() / 1000 }
```

Rounds to 3 decimal places (~111 metre precision). Used as the cache key in both caches — two nearby coordinates produce the same key and share the same cache entry.

---

## Data Layer — Network

### `APIClient.swift`

Defines `APIClientProtocol` with one generic async method:

```swift
protocol APIClientProtocol {
    func request<T: Decodable>(endpoint: Endpoint) async throws -> T
}
```

`APIClient` implements it using **Alamofire**:

```swift
final class APIClient: APIClientProtocol {
    func request<T: Decodable>(endpoint: Endpoint) async throws -> T {
        try await AF.request(endpoint.url)
            .validate()
            .serializingDecodable(T.self)
            .value
    }
}
```

- `.validate()` rejects non-2xx HTTP responses.
- The caller specifies `T` — the client has no knowledge of AQI or booking structures.
- The protocol type means it can be swapped with a mock client in tests.

---

### `Endpoint.swift`

An `enum` that builds URLs for each API:

```swift
enum Endpoint {
    case airQuality(latitude: Double, longitude: Double)
    case reverseGeocode(latitude: Double, longitude: Double)

    var url: String { ... }
}
```

| Case | API |
|---|---|
| `.airQuality(lat, lon)` | `https://api.waqi.info/feed/geo:{lat};{lon}/?token=...` |
| `.reverseGeocode(lat, lon)` | `https://api.bigdatacloud.net/data/reverse-geocode-client?...` |

Adding a new API call = adding one new enum case.

---

### `APIError.swift`

```swift
enum APIError: Error {
    case invalidURL
    case decodingError
    case serverError
}
```

`serverError` is thrown by `AirQualityRepositoryImpl` when the WAQI API returns `status != "ok"`.

---

## Data Layer — DTOs

DTOs (Data Transfer Objects) are the **raw shapes of API JSON responses**. Completely separate from domain models — the domain layer never sees these.

### `AQIResponseDTO.swift`

```swift
struct AQIResponseDTO: Codable {
    let status: String
    let data: AQIDataDTO?
}
struct AQIDataDTO: Codable { let aqi: Int }
```

Has a **custom `init(from:)`** because the WAQI API has a quirk: when there is an error, the `data` field is a `String` instead of an object. Using `try?` to decode `AQIDataDTO` silently returns `nil` instead of crashing the entire decode.

> **Interview point:** This is a real-world API quirk — the same JSON key has two different types depending on success/error state. The custom decoder handles it gracefully without `try/catch` at the call site.

---

### `ReverseGeocodeDTO.swift`

Models the BigDataCloud response:

```
ReverseGeocodeDTO
  └── LocalityInfoDTO
        └── [AdministrativeDTO]  { name: String, order: Int }
```

Each `AdministrativeDTO` is one administrative boundary (country → province → city → district). The `order` field indicates specificity — higher order = more local/specific.

---

### `BookDTO.swift`

```swift
struct BookRequestDTO: Codable { let a: LocationDTO; let b: LocationDTO }
struct BookResponseDTO: Codable { let id: UUID; let a: LocationDTO; let b: LocationDTO; let price: Double }
struct LocationDTO: Codable { let latitude: Double; let longitude: Double; let aqi: Int; let name: String }
```

`LocationDTO.name` is `nickname ?? address` — if the user set a nickname, that is what gets sent to the server.

---

### `Mappers.swift`

Two mapping functions as extensions — the boundary between Data and Domain:

**Domain → DTO** (`Location.toDTO()`):
```swift
extension Location {
    func toDTO() -> LocationDTO {
        LocationDTO(latitude: latitude, longitude: longitude, aqi: aqi, name: nickname ?? address)
    }
}
```

**DTO → Domain** (`BookResponseDTO.toDomain()`):
```swift
extension BookResponseDTO {
    func toDomain() -> Book {
        Book(id: id, source: Location(...a), destination: Location(...b), price: price)
    }
}
```

> **Interview point:** Mappers are the only place where Data and Domain types touch each other. The Domain layer itself never imports or knows about DTOs.

---

## Data Layer — Cache

### `LocationCacheManager.swift`

Two Swift `actor`s in one file:

#### `LocationCacheManager` (actor)

- Caches **address strings**, keyed by `"lat_lon"` (rounded to 3 decimal places).
- `LocationRepositoryImpl` checks this before every API call.
- Cache miss → call API → save result → return address.
- Being a Swift `actor` means all access is automatically serialized — no locks, no race conditions.

#### `SavedLocationCache` (actor)

- Caches full **`Location` objects** (with AQI, address, optional nickname).
- Populated every time the user presses "Set A" or "Set B".
- Powers Screen 5 — the cached locations picker.
- `allLocations()` returns all saved locations sorted alphabetically by address.

> **Interview point:** I chose Swift `actor` over a class with `DispatchQueue` or `NSLock` because actors enforce data isolation at the **compiler level** — you physically cannot access the mutable state from the wrong context without `await`.

---

## Data Layer — Repository Implementations

### `AirQualityRepositoryImpl.swift`

Implements `AirQualityRepository` protocol.

1. Calls `apiClient.request(endpoint: .airQuality(lat, lon))` → `AQIResponseDTO`
2. Guards `status == "ok"` and `data != nil`, otherwise throws `APIError.serverError`
3. Returns `data.aqi` as a plain `Int`

---

### `LocationRepositoryImpl.swift`

Implements `LocationRepository` protocol with **cache-first strategy**:

1. Check `LocationCacheManager.shared.get(lat, lon)` → if hit, return immediately (zero network cost)
2. On miss: call `apiClient.request(endpoint: .reverseGeocode(lat, lon))` → `ReverseGeocodeDTO`
3. Sort `administrative` array by descending `order` (most specific first)
4. Take top 2 entries, join with `", "` → e.g., `"Gangnam-gu, Seoul"`
5. Save to cache, return address

> **Interview point:** The cache-first pattern means if the user pans back to a previously visited area, the address returns instantly from memory with zero network cost.

---

### `BookRepositoryImpl.swift`

Implements `BookRepository` protocol.

**`createBook(source:destination:)`:**
1. `source.toDTO()` + `destination.toDTO()` → `BookRequestDTO`
2. `service.createBook(request:)` → `BookResponseDTO`
3. `response.toDomain()` → `Book`

**`fetchHistory(year:month:)`:**
1. `service.fetchBooks(year:month:)` → `[BookResponseDTO]`
2. `.map { $0.toDomain() }` → `[Book]`

---

## Domain Layer — Models

### `Location.swift`

```swift
struct Location: Identifiable, Codable, Equatable {
    let id: UUID
    let latitude: Double
    let longitude: Double
    let address: String       // immutable — set once from reverse-geocode
    var nickname: String?     // mutable — user can set/change anytime
    var aqi: Int              // mutable — refreshed in background
}
```

- `id: UUID` auto-generated — required for `Identifiable` (SwiftUI `List`).
- `address` is `let` — the geocoded name never changes.
- `nickname` and `aqi` are `var` — they are updated after initial creation.

---

### `Book.swift`

```swift
struct Book: Identifiable, Codable {
    let id: UUID
    let source: Location
    let destination: Location
    let price: Double
}
```

Fully immutable — once created from the server response, nothing changes. `Codable` allows it to be stored/retrieved if persistence is added later.

---

## Domain Layer — Repository Protocols

These protocols are the **contracts** the Domain defines — the Data layer fulfills them. The Domain layer never imports Alamofire, CoreData, or any framework.

### `AirQualityRepository.swift`
```swift
protocol AirQualityRepository {
    func fetchAQI(latitude: Double, longitude: Double) async throws -> Int
}
```

### `LocationRepository.swift`
```swift
protocol LocationRepository {
    func reverseGeocode(latitude: Double, longitude: Double) async throws -> String
}
```

### `BookRepository.swift`
```swift
protocol BookRepository {
    func createBook(source: Location, destination: Location) async throws -> Book
    func fetchHistory(year: Int, month: Int) async throws -> [Book]
}
```

> **Interview point:** These protocols are what make Clean Architecture testable. The ViewModel talks to use cases, use cases talk to these protocols — in tests, you swap every protocol with a mock and never touch real network or storage code.

---

## Domain Layer — Use Cases

Each use case has a **protocol** (the testable interface) and a **Default class** (the real implementation).

### Use Case Protocols

| Protocol | Method Signature |
|---|---|
| `FetchAQIUseCase` | `execute(latitude:longitude:) async throws -> Int` |
| `ReverseGeocodeUseCase` | `execute(latitude:longitude:) async throws -> String` |
| `CreateBookUseCase` | `execute(source:destination:) async throws -> Book` |
| `GetBookingHistoryUseCase` | `execute(year:month:) async throws -> [Book]` |

### Default Implementations

All four follow the exact same pattern:

```swift
final class DefaultFetchAQIUseCase: FetchAQIUseCase {
    private let repository: AirQualityRepository

    init(repository: AirQualityRepository) {
        self.repository = repository
    }

    func execute(latitude: Double, longitude: Double) async throws -> Int {
        try await repository.fetchAQI(latitude: latitude, longitude: longitude)
    }
}
```

- `final` — not meant to be subclassed.
- Constructor-injected repository typed as a protocol — not a concrete class.
- Today they are thin delegation layers; the use case class is the correct place to add business logic (validation, combining multiple sources, transformations) in future.

---

## Presentation Layer — ViewModel

### `MapViewModel.swift`

`@MainActor final class MapViewModel: ObservableObject` — the **single brain** for all 5 screens.

#### Supporting Types (also in this file)

**`LocationSlot` enum:**
```swift
enum LocationSlot: Hashable { case a, b }
```
Used everywhere a location needs to be identified as "the source" or "the destination".

**`AppScreen` enum:**
```swift
enum AppScreen: Hashable {
    case nickname(slot: LocationSlot)        // Screen 2
    case bookResult                          // Screen 3
    case history                             // Screen 4
    case cachedLocations(slot: LocationSlot) // Screen 5
}
```
Type-safe navigation destinations — appended to `NavigationPath` to push screens.

---

#### Published State

| Property | Type | Purpose |
|---|---|---|
| `navPath` | `NavigationPath` | Drives all navigation — ViewModel owns the full stack |
| `currentAQI` | `Int` | Live value shown in the AQI badge |
| `locationA` | `Location?` | Source location (Point A) |
| `locationB` | `Location?` | Destination location (Point B) |
| `bookingState` | `BookingState` | `.setA` → `.setB` → `.book` state machine |
| `isLoading` | `Bool` | Shows/hides loading overlay |
| `errorMessage` | `String?` | Triggers error alert when non-nil |
| `currentBook` | `Book?` | Screen 3 — result of POST booking |
| `historyBooks` | `[Book]` | Screen 4 — booking history list |
| `cachedLocations` | `[Location]` | Screen 5 — previously visited locations |
| `nicknameInput` | `String` | Two-way bound to TextField on Screen 2 |

---

#### Key Methods

**`updateAQI(lat, lon)`** — Debounced AQI refresh:
```
Cancel previous aqiTask
→ Wait 500ms (Task.sleep)
→ Fetch AQI from use case
→ Update currentAQI
```
If the user keeps panning, the previous Task is cancelled — only the final resting position triggers a network call. Errors are silently ignored (printed only) — AQI failure should never block the user.

---

**`vButtonTapped(lat, lon)`** — Routes based on current state:
- `.setA` or `.setB` → `fetchAndSetLocation`
- `.book` → `createBooking`

---

**`fetchAndSetLocation(lat, lon)`** — The main "Set A / Set B" flow:
1. `isLoading = true`
2. Call `reverseGeocodeUseCase.execute` (required — failure shows error)
3. Call `fetchAQIUseCase.execute` with `try?` (non-blocking — AQI failure gives `0`)
4. Build `Location` object
5. Save to `SavedLocationCache` (for Screen 5)
6. Store in `locationA` or `locationB` based on current `bookingState`
7. Advance `bookingState` (`.setA` → `.setB` → `.book`)
8. `navPath.append(.nickname(slot:))` → navigate to NicknameView

---

**`confirmNickname(for:)`** — Nickname confirmation:
1. Trim whitespace + enforce 20-char max via `.prefix(20)`
2. Set `nickname` on the correct location (only if non-empty)
3. Clear `nicknameInput`
4. `navPath.removeLast()` — pop back to map

---

**`createBooking()`** — POST booking:
1. `isLoading = true`
2. `createBookUseCase.execute(source: locationA, destination: locationB)` → `Book`
3. `currentBook = book`
4. `navPath.append(.bookResult)` → navigate to BookConfirmView

---

**`backFromBookResult()`** — Called when leaving Screen 3:
- `navPath = NavigationPath()` — clears the entire stack back to the map
- `reset()` — clears all location state

---

**`navigateToHistory()`** — Navigate to Screen 4:
1. `isLoading = true`
2. Fetch history for current year/month
3. `navPath.append(.history)`

---

**`prefillFromBooking(_:)`** — Tap a history row to restore on map:
1. Set `locationA = book.source`, `locationB = book.destination`
2. Set `bookingState = .book`
3. `navPath = NavigationPath()` — jump back to map
4. Use `async let` to fetch both AQIs **in parallel**:
   ```swift
   async let aqiA = fetchAQIUseCase.execute(latitude: book.source.latitude, ...)
   async let aqiB = fetchAQIUseCase.execute(latitude: book.destination.latitude, ...)
   ```
5. Update both locations with fresh AQIs

> **Interview point:** `async let` launches both fetches simultaneously — they run concurrently and we `await` both at the same point. This halves the wait time compared to sequential `await`.

---

**`selectCachedLocation(_:for:)`** — Pick from Screen 5:
1. Set the location into the correct slot
2. Recalculate `bookingState` based on which slots are now filled
3. `navPath.removeLast()` — pop back

---

**`reset()`** — Full state clear:
- Cancels `aqiTask`
- Nils out `locationA`, `locationB`, `currentBook`
- Resets `bookingState = .setA`
- Clears `errorMessage`, `nicknameInput`

> **Interview point:** `@MainActor` on the ViewModel guarantees every `@Published` property update happens on the main thread — no `DispatchQueue.main.async` needed anywhere. All async work runs in structured `Task {}` blocks which inherit the actor context automatically.

---

## Presentation Layer — Components

### `BookingState.swift`

```swift
enum BookingState {
    case setA, setB, book

    var buttonTitle: String {
        switch self {
        case .setA: return "Set A"
        case .setB: return "Set B"
        case .book: return "Book"
        }
    }
}
```

A simple state machine enum. Also provides the label for the yellow action button — it changes as the user progresses through the booking flow.

---

### `GoogleMapView.swift` — `AppleMapView`

`UIViewRepresentable` wrapping `MKMapView` for use in SwiftUI:

- **`makeUIView`**: Creates the map, sets `.follow` tracking mode so it auto-centers on GPS the moment permission is granted.
- **`updateUIView`**: Called when SwiftUI bindings change. Guards against `isUserInteracting` to avoid fighting user drag gestures. Uses a `0.0001°` threshold to skip micro-updates. If an external caller (e.g., prefill from history) changes `latitude`/`longitude`, it stops GPS tracking and animates to the new position.
- **`onCameraIdle` closure**: Called with the map's new center when panning stops — triggers the debounced AQI update.

---

### `Coordinator.swift`

`MKMapViewDelegate` nested inside `AppleMapView` as an extension:

- `regionWillChangeAnimated` → `isUserInteracting = true` (map is moving)
- `regionDidChangeAnimated` → `isUserInteracting = false`, writes center back to `parent.latitude/longitude` bindings, fires `onCameraIdle`

> **Interview point:** The `isUserInteracting` flag prevents a feedback loop. Without it: map moves → writes coordinate to binding → `updateUIView` called → tries to re-center map → map moves again → infinite oscillation.

---

### `CenterMarkerView.swift`

```
ZStack {
    Black circle (56×56)
    White mappin SF Symbol
}
```

Always centered on screen via `ZStack`. The concept is: **the map moves under the pin**, not the other way around. This eliminates the complexity of draggable map annotations.

---

### `AQIBadgeView.swift`

A display-only component. Takes an `Int` value and renders a white rounded card:
- "aqi" label in secondary text
- The number in large bold primary text
- Shadow for elevation effect

Shown top-right on the map, updated live as the map center changes.

---

## Presentation Layer — Screens

### Screen 1 — `MapScreen.swift` (Root)

The root screen that owns the `NavigationStack`:

```swift
NavigationStack(path: $viewModel.navPath) {
    mapContent
        .navigationDestination(for: AppScreen.self) { screen in
            switch screen {
            case .nickname(let slot): NicknameView(viewModel: viewModel, slot: slot)
            case .bookResult:         BookConfirmView(viewModel: viewModel)
            case .history:            HistoryScreen(viewModel: viewModel)
            case .cachedLocations(let slot): CachedLocationsScreen(viewModel: viewModel, targetSlot: slot)
            }
        }
}
```

**Local state:**
- `latitude`, `longitude` — the map's current center (updated by `Coordinator`)
- `hasSetInitialLocation` — ensures the map jumps to GPS only once on first fix; after that the user is free to pan

**Layout (ZStack):**
1. `AppleMapView` (full screen, ignores safe area)
2. `CenterMarkerView` (fixed center overlay)
3. VStack overlay:
   - Top: History button (top-left) + AQI badge (top-right)
   - Bottom: A/B label panel + yellow action button

**Bottom panel behaviour:**
- A row: tappable. If location set → go to NicknameView (edit). If not set → go to CachedLocationsScreen (pick).
- B row: same logic.
- Yellow button: label = `bookingState.buttonTitle`. Disabled during loading.

**Other behaviours:**
- `onAppear` → `locationManager.requestPermission()`
- `onReceive(locationManager.$location)` → sets initial map center on first GPS fix only
- Error alert driven by `viewModel.errorMessage`
- Loading overlay (semi-transparent black + `ProgressView`) when `viewModel.isLoading`

---

### Screen 2 — `NicknameView.swift`

Shown after setting A or B, or when tapping an already-set label.

**What it shows:**
- Header: "A" or "B" label + current address/nickname
- AQI value for the location
- TextField bound to `$viewModel.nicknameInput`
- Character counter `"N / 20"` below the field
- Yellow "V" (confirm) button

**Behaviours:**
- `onChange` on the TextField enforces the 20-char max live as the user types
- `onAppear` pre-fills the field if the location already has a nickname
- `onDisappear` clears `nicknameInput` if the user swipes back without confirming
- Confirm button: dismisses keyboard + calls `viewModel.confirmNickname(for: slot)`

---

### Screen 3 — `BookConfirmView.swift`

Shown after a successful booking POST.

**What it shows:**
- Location A section: address/nickname + AQI + nickname (if set)
- Location B section: same
- Price row: `₩{price}`
- "View History" button → `viewModel.navigateToHistory()`
- "Back to Map" button + custom back button in toolbar

**Custom back button:**
`.navigationBarBackButtonHidden(true)` + a custom toolbar button that calls `viewModel.backFromBookResult()`.  
This is intentional — the standard SwiftUI back would just pop the view but leave the map with stale A/B data. The custom back **fully resets** the map state.

---

### Screen 4 — `HistoryScreen.swift`

Monthly booking history.

**Header:**
- Total Count: `historyBooks.count`
- Total Price: `historyBooks.reduce(0) { $0 + $1.price }` — computed property, always in sync

**List:**
- Each row: A name, B name, price
- Shows nickname if set, otherwise address
- Tapping a row: `viewModel.prefillFromBooking(book)` — restores A/B on the map and jumps back to Screen 1
- Empty state: "No bookings this month"

**`onAppear`:** Calls `viewModel.refreshHistory()` so data is always fresh when the screen appears.

---

### Screen 5 — `CachedLocationsScreen.swift`

Reached by tapping an **unset** A or B label on the map.

**What it shows:**
- Empty state: `mappin.slash` icon + instructions
- Populated state: List of every location the user has ever set as A or B
  - Name (nickname if set, otherwise address)
  - Coordinates to 4 decimal places
  - AQI value

**Behaviours:**
- Tapping a row: `viewModel.selectCachedLocation(location, for: targetSlot)` → assigns the cached location and pops back
- `onAppear` refreshes from `SavedLocationCache.shared.allLocations()` sorted alphabetically

---

## Testing

### `BookService.swift` (protocol)

```swift
protocol BookService {
    func createBook(request: BookRequestDTO) async throws -> BookResponseDTO
    func fetchBooks(year: Int, month: Int) async throws -> [BookResponseDTO]
}
```

The service protocol that sits between `BookRepositoryImpl` and the concrete implementation. Changing from mock to real API = swap one line in `AppDIContainer`.

---

### `MockBookService.swift` (actor)

In-memory `actor` implementing `BookService`:

- **Pre-seeded** with 2 Korean bookings so the History screen shows data immediately on first launch (no empty state for reviewers).
- `createBook`: Generates a new `BookResponseDTO` with a fresh `UUID` and `mockPrice = 10000`, appends to the in-memory array, returns it.
- `fetchBooks`: Returns the entire array (ignores year/month — all bookings visible regardless of date).
- Being an `actor` means the mutable `books` array is safe from concurrent access.

---

### Mock Use Cases (for Unit Tests)

All four follow the same test-double pattern:

```swift
final class MockFetchAQIUseCase: FetchAQIUseCase {
    var stubbedResult: Int = 42   // happy path return value
    var shouldFail = false        // set true to test error path
    var callCount = 0             // assert it was called N times

    func execute(latitude: Double, longitude: Double) async throws -> Int {
        callCount += 1
        if shouldFail { throw URLError(.badServerResponse) }
        return stubbedResult
    }
}
```

| Mock Class | Protocol | Extra Properties |
|---|---|---|
| `MockFetchAQIUseCase` | `FetchAQIUseCase` | `stubbedResult: Int = 42` |
| `MockReverseGeocodeUseCase` | `ReverseGeocodeUseCase` | `stubbedAddress = "Mock Street 1"` |
| `MockCreateBookUseCase` | `CreateBookUseCase` | `stubbedBook`, `capturedSource`, `capturedDestination` |
| `MockGetBookingHistoryUseCase` | `GetBookingHistoryUseCase` | `stubbedBooks: [Book]` |

`MockCreateBookUseCase` is the most detailed — it captures the exact `source` and `destination` passed in, letting tests assert the ViewModel sent the right data.

> **Interview point:** Because `MapViewModel` only holds protocol types for its use cases, these mocks inject with zero changes to production code. Tests can verify: correct method called, correct arguments passed, correct state after success, correct error handling after failure.

---

## End-to-End Data Flow

### User pans the map → AQI updates

```
User drags map
  └─► MKMapViewDelegate.regionDidChangeAnimated (Coordinator)
        └─► parent.latitude/longitude updated (Binding)
              └─► onCameraIdle(lat, lon) closure called
                    └─► MapViewModel.updateAQI(lat, lon)
                          └─► Cancel previous aqiTask
                                └─► Task.sleep(500ms)  [debounce]
                                      └─► FetchAQIUseCase.execute(lat, lon)
                                            └─► AirQualityRepositoryImpl.fetchAQI
                                                  └─► APIClient.request(.airQuality)
                                                        └─► WAQI API (HTTP GET)
                                                              └─► AQIResponseDTO
                                                                    └─► Int (aqi)
                                                                          └─► currentAQI = result
                                                                                └─► AQIBadgeView re-renders
```

---

### User taps "Set A"

```
User taps yellow button
  └─► MapViewModel.vButtonTapped(lat, lon)
        └─► bookingState == .setA → fetchAndSetLocation(lat, lon)
              ├─► isLoading = true
              ├─► ReverseGeocodeUseCase.execute(lat, lon)
              │     └─► LocationRepositoryImpl.reverseGeocode(lat, lon)
              │           ├─► LocationCacheManager.get(lat, lon) → cache HIT? return immediately
              │           └─► cache MISS → APIClient.request(.reverseGeocode)
              │                 └─► BigDataCloud API → ReverseGeocodeDTO
              │                       └─► sort administrative by order desc
              │                             └─► take top 2 → join → "District, City"
              │                                   └─► LocationCacheManager.save(lat, lon, address)
              ├─► FetchAQIUseCase.execute(lat, lon) [try? — silent failure]
              ├─► Location(lat, lon, address, aqi) created
              ├─► SavedLocationCache.save(location)
              ├─► locationA = location
              ├─► bookingState = .setB
              └─► navPath.append(.nickname(slot: .a)) → NicknameView appears
```

---

### User confirms nickname → taps "Book"

```
User types nickname → taps "V"
  └─► MapViewModel.confirmNickname(for: .a)
        └─► locationA?.nickname = trimmed input
              └─► navPath.removeLast() → back to map

User taps "Set B" → same flow for locationB → bookingState = .book

User taps "Book"
  └─► MapViewModel.vButtonTapped(lat, lon)
        └─► bookingState == .book → createBooking()
              ├─► isLoading = true
              ├─► CreateBookUseCase.execute(source: locationA, destination: locationB)
              │     └─► BookRepositoryImpl.createBook(source, destination)
              │           ├─► source.toDTO() → LocationDTO
              │           ├─► destination.toDTO() → LocationDTO
              │           ├─► BookRequestDTO(a:, b:) created
              │           ├─► MockBookService.createBook(request)
              │           │     └─► BookResponseDTO(id: UUID(), a:, b:, price: 10000)
              │           └─► BookResponseDTO.toDomain() → Book
              ├─► currentBook = book
              └─► navPath.append(.bookResult) → BookConfirmView appears
```

---

## Key Design Decisions

### 1. Clean Architecture — Why?

The Domain layer has zero framework dependencies. Use cases and models can be unit-tested without a simulator, without network, without UI. Business logic is isolated from infrastructure concerns.

### 2. Protocol-based DI everywhere

Every layer boundary uses a protocol:
- `APIClientProtocol` — swap network library without touching repositories
- `AirQualityRepository`, `LocationRepository`, `BookRepository` — swap implementations without touching use cases
- Use case protocols — swap real logic with mocks without touching the ViewModel

Result: **every component is independently testable**.

### 3. `@MainActor` on ViewModel

All `@Published` writes are guaranteed on the main thread at the type level. No `DispatchQueue.main.async` scattered across async callbacks. The compiler enforces it.

### 4. Task cancellation for debounce

```swift
aqiTask?.cancel()
aqiTask = Task {
    try await Task.sleep(for: .milliseconds(500))
    ...
}
```

Cancelling a `Task` before creating a new one is a clean, structured-concurrency way to debounce. No `Timer`, no Combine, no external dependencies.

### 5. Swift `actor` for caches

Both caches are Swift actors — the compiler prevents data races at compile time. No manual locking needed. The `await` at the call site makes the asynchronous access explicit and readable.

### 6. Fixed center pin (not a draggable annotation)

`CenterMarkerView` is a static SwiftUI overlay in a `ZStack`. The **map moves under the pin**. This is simpler, more reliable, and performs better than managing a draggable `MKAnnotation`.

### 7. `NavigationPath` owned by ViewModel

The ViewModel holds `@Published var navPath = NavigationPath()`. This means:
- The ViewModel can push/pop screens programmatically from any async context
- Views never call `dismiss()` directly — they call ViewModel methods
- Deep-linking or full stack resets (e.g., `navPath = NavigationPath()`) are trivial

### 8. `async let` for parallel AQI fetches

In `prefillFromBooking`, both AQI calls are launched simultaneously:
```swift
async let aqiA = fetchAQIUseCase.execute(...)
async let aqiB = fetchAQIUseCase.execute(...)
if let a = try? await aqiA { locationA?.aqi = a }
if let b = try? await aqiB { locationB?.aqi = b }
```
This halves the wait time compared to two sequential `await` calls.

### 9. `try?` for non-critical operations

AQI failure when setting a location defaults to `0` instead of blocking the user:
```swift
let aqi = (try? await fetchAQIUseCase.execute(...)) ?? 0
```
The reverse-geocode (address) is critical — its failure shows an error alert and stops the flow. AQI is supplementary — its failure is silent.

### 10. Custom back button on BookConfirmView

The standard SwiftUI back button just pops the screen, leaving `locationA`/`locationB` set. The custom back button calls `backFromBookResult()` which resets the entire map state — preventing the user from being stuck in a half-completed booking flow.

---

*Built with SwiftUI • Clean Architecture • Swift Concurrency (async/await, actor, Task) • Alamofire • MapKit • WAQI API • BigDataCloud API*
