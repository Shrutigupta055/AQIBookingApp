import SwiftUI

// Screen 5 — Cached locations picker.
// Reached by tapping an UNSET A or B label on the map screen.
// Lets the user pick a previously searched location as A or B.
struct CachedLocationsScreen: View {

    @ObservedObject var viewModel: MapViewModel
    let targetSlot: LocationSlot

    var body: some View {

        Group {

            if viewModel.cachedLocations.isEmpty {

                VStack(spacing: 12) {
                    Spacer()
                    Image(systemName: "mappin.slash")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("No cached locations yet")
                        .foregroundStyle(.secondary)
                    Text(
                        "Move the map to a position and press \"\(targetSlot == .a ? "Set A" : "Set B")\" to save it here."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    Spacer()
                }

            } else {

                List(viewModel.cachedLocations) { location in

                    Button {
                        viewModel.selectCachedLocation(
                            location,
                            for: targetSlot
                        )
                    } label: {

                        VStack(alignment: .leading, spacing: 4) {

                            Text(location.nickname ?? location.address)
                                .font(.subheadline)
                                .foregroundStyle(.primary)

                            HStack(spacing: 16) {

                                Text(
                                    String(
                                        format: "%.4f, %.4f",
                                        location.latitude,
                                        location.longitude
                                    )
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)

                                Text("aqi \(location.aqi)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle(
            targetSlot == .a
                ? "Select Location A"
                : "Select Location B"
        )
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Task {
                viewModel.cachedLocations =
                    await SavedLocationCache.shared.allLocations()
            }
        }
    }
}
