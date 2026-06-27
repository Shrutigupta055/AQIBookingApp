import SwiftUI
import Combine
import CoreLocation
import MapKit

struct MapScreen: View {

    @StateObject var viewModel: MapViewModel
    @StateObject private var locationManager = LocationManager()

    @State private var latitude = 0.0
    @State private var longitude = 0.0
    @State private var hasSetInitialLocation = false

    var body: some View {

        NavigationStack(path: $viewModel.navPath) {

            mapContent
                .navigationBarHidden(true)
                .navigationDestination(for: AppScreen.self) { screen in

                    switch screen {

                    case .nickname(let slot):
                        NicknameView(viewModel: viewModel, slot: slot)

                    case .bookResult:
                        BookConfirmView(viewModel: viewModel)

                    case .history:
                        HistoryScreen(viewModel: viewModel)

                    case .cachedLocations(let slot):
                        CachedLocationsScreen(
                            viewModel: viewModel,
                            targetSlot: slot
                        )
                    }
                }
        }
    }

    // MARK: - Map content (Screen 1)

    private var mapContent: some View {

        ZStack {

            AppleMapView(
                latitude: $latitude,
                longitude: $longitude
            ) { lat, lon in
                viewModel.updateAQI(latitude: lat, longitude: lon)
            }
            .ignoresSafeArea()

            CenterMarkerView()

            VStack(spacing: 0) {

                // ── Top navigation bar ───────────────────────────────
                HStack {

                    // History button – top left
                    Button {
                        viewModel.navigateToHistory()
                    } label: {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(.primary)
                            .padding(14)
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .shadow(color: .black.opacity(0.14), radius: 10, y: 3)
                    }
                    .padding(.leading, 12)
                    .padding(.top, 16)

                    Spacer()

                    // AQI badge – top right
                    AQIBadgeView(value: viewModel.currentAQI)
                        .padding(.trailing, 12)
                        .padding(.top, 16)
                }

                Spacer()

                bottomPanel
            }

            // Loading overlay
            if viewModel.isLoading {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.5)
            }
        }
        .onAppear {
            locationManager.requestPermission()
        }
        .onReceive(locationManager.$location) { location in
            guard let location else { return }
            
            guard !hasSetInitialLocation else { return }
            hasSetInitialLocation = true
            latitude = location.latitude
            longitude = location.longitude
        }
        .alert(
            "Something went wrong",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        ) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: - Bottom panel

    private var bottomPanel: some View {

        HStack(spacing: 0) {

            VStack(spacing: 0) {

                // A label – tappable
                Button {
                    viewModel.labelTapped(slot: .a)
                } label: {
                    labelRow(
                        letter: "A",
                        text: viewModel.locationA?.nickname
                            ?? viewModel.locationA?.address,
                        isActive: viewModel.bookingState == .setA
                    )
                }
                .buttonStyle(.plain)

                Divider()

                // B label – tappable
                Button {
                    viewModel.labelTapped(slot: .b)
                } label: {
                    labelRow(
                        letter: "B",
                        text: viewModel.locationB?.nickname
                            ?? viewModel.locationB?.address,
                        isActive: viewModel.bookingState == .setB
                    )
                }
                .buttonStyle(.plain)
            }
            .background(.white)

            // Action button (Set A / Set B / Book)
            Button {
                viewModel.vButtonTapped(
                    latitude: latitude,
                    longitude: longitude
                )
            } label: {
                Text(viewModel.bookingState.buttonTitle)
                    .font(.headline)
                    .bold()
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .frame(width: 90)
                    .frame(maxHeight: .infinity)
                    .background(Color.yellow)
            }
            .disabled(viewModel.isLoading)
        }
        .frame(height: 116)
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: 20,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: 20
            )
        )
        .shadow(color: .black.opacity(0.12), radius: 16, y: -4)
    }

    private func labelRow(
        letter: String,
        text: String?,
        isActive: Bool
    ) -> some View {

        HStack(spacing: 12) {

            Text(letter)
                .font(.headline)
                .bold()
                .foregroundStyle(isActive ? Color.yellow : .primary)
                .frame(width: 18)

            Text(text ?? "")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Spacer()
        }
        .frame(height: 58)
        .padding(.horizontal, 20)
        .background(.white)
    }
}
