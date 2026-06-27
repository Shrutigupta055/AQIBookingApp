import SwiftUI

struct BookConfirmView: View {

    @ObservedObject var viewModel: MapViewModel

    var body: some View {

        VStack(alignment: .leading, spacing: 0) {

            if let book = viewModel.currentBook {

                locationSection(label: "A", location: book.source)
                Divider()

                locationSection(label: "B", location: book.destination)
                Divider()

                HStack {
                    Text("price")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("₩\(Int(book.price))")
                        .bold()
                }
                .padding()
            }

            Spacer()

            // View History
            Button {
                viewModel.navigateToHistory()
            } label: {
                Text("View History")
                    .font(.subheadline)
                    .bold()
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        viewModel.isLoading ? Color.gray : Color.yellow
                    )
            }
            .disabled(viewModel.isLoading)
            .padding(.horizontal)

            // Back to initial state
            Button {
                viewModel.backFromBookResult()
            } label: {
                Text("Back to Map")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .padding([.horizontal, .bottom])
        }
        .navigationTitle("Booking Result")
        .navigationBarTitleDisplayMode(.inline)
        // Override back button: going back RESETS the map state
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    viewModel.backFromBookResult()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Map")
                    }
                }
            }
        }
    }

    private func locationSection(
        label: String,
        location: Location
    ) -> some View {

        VStack(alignment: .leading, spacing: 6) {

            HStack(spacing: 14) {
                Text(label).font(.title2).bold()
                Text(location.nickname ?? location.address)
                    .lineLimit(1)
                Spacer()
            }

            HStack {
                Text("aqi").foregroundStyle(.secondary)
                Spacer()
                Text("\(location.aqi)")
            }
            .font(.subheadline)

            if let nickname = location.nickname {
                HStack {
                    Text("nickname").foregroundStyle(.secondary)
                    Spacer()
                    Text(nickname)
                }
                .font(.subheadline)
            }
        }
        .padding()
    }
}
