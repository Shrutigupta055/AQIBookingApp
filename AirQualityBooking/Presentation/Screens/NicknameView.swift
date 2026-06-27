import SwiftUI


struct NicknameView: View {

    @ObservedObject var viewModel: MapViewModel
    let slot: LocationSlot

    @FocusState private var isFieldFocused: Bool

    private var location: Location? {
        slot == .a ? viewModel.locationA : viewModel.locationB
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 0) {

            if let loc = location {

                // ── Header ───────────────────────────────────────────
                HStack(alignment: .firstTextBaseline, spacing: 12) {

                    Text(slot == .a ? "A" : "B")
                        .font(.title)
                        .bold()

                    Text(loc.nickname ?? loc.address)
                        .font(.title3)
                        .bold()
                        .lineLimit(2)

                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 10)

                // ── AQI row ──────────────────────────────────────────
                HStack {
                    Text("aqi")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(loc.aqi)")
                        .bold()
                }
                .font(.subheadline)
                .padding(.horizontal, 20)
                .padding(.bottom, 20)

                Divider()
            }

            Spacer()

            // ── Nickname input ────────────────────────────────────
            VStack(alignment: .leading, spacing: 6) {

                TextField("nickname", text: $viewModel.nicknameInput)
                    .focused($isFieldFocused)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    )
                    .onChange(of: viewModel.nicknameInput) { _, new in
                        if new.count > Constants.maxNicknameLength {
                            viewModel.nicknameInput = String(
                                new.prefix(Constants.maxNicknameLength)
                            )
                        }
                    }

                Text("\(viewModel.nicknameInput.count) / \(Constants.maxNicknameLength)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)

            // ── Confirm button ────────────────────────────────────
            Button {
                isFieldFocused = false
                viewModel.confirmNickname(for: slot)
            } label: {
                Text("V")
                    .font(.headline)
                    .bold()
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Color.yellow)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Color(.systemBackground))
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Pre-fill if location already has a nickname
            if let existing = location?.nickname {
                viewModel.nicknameInput = existing
            }
        }
        .onDisappear {
            // Clear input if user swipes back without confirming
            viewModel.nicknameInput = ""
        }
    }
}
