import SwiftUI

struct HistoryScreen: View {

    @ObservedObject var viewModel: MapViewModel

    private var totalPrice: Double {
        viewModel.historyBooks.reduce(0) { $0 + $1.price }
    }

    var body: some View {

        VStack(spacing: 0) {

            HStack {
                Spacer()

                VStack(spacing: 4) {
                    Text("Total Count")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(viewModel.historyBooks.count)")
                        .font(.title)
                        .bold()
                }

                Spacer()

                Divider().frame(height: 44)

                Spacer()

                VStack(spacing: 4) {
                    Text("Total Price")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("₹\(Int(totalPrice))")
                        .font(.title)
                        .bold()
                }

                Spacer()
            }
            .padding(.vertical)

            Divider()

            if viewModel.historyBooks.isEmpty {

                Spacer()
                Text("No bookings this month")
                    .foregroundStyle(.secondary)
                Spacer()

            } else {

                List(viewModel.historyBooks) { book in

                    Button {
                        viewModel.prefillFromBooking(book)
                    } label: {
                        bookingRow(book)
                    }
                    .buttonStyle(.plain)
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.refreshHistory()
        }
    }

    private func bookingRow(_ book: Book) -> some View {

        VStack(alignment: .leading, spacing: 4) {

            HStack(spacing: 10) {
                Text("A").bold().frame(width: 16)
                Text(book.source.nickname ?? book.source.address)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            HStack(spacing: 10) {
                Text("B").bold().frame(width: 16)
                Text(book.destination.nickname ?? book.destination.address)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Text("₹\(Int(book.price))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .font(.subheadline)
        .padding(.vertical, 6)
    }
}
