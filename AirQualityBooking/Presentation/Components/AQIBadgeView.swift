import SwiftUI

struct AQIBadgeView: View {

    let value: Int

    var body: some View {

        HStack(spacing: 6) {

            Text("aqi")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("\(value)")
                .font(.title)
                .bold()
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.14), radius: 10, y: 3)
    }
}
