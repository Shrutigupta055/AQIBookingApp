import SwiftUI

struct AQIBadgeView: View {

    let value: Int

    var body: some View {

        HStack {

            Text("aqi")

            Text("\(value)")
                .bold()
        }
        .padding()
        .background(.white)
        .cornerRadius(8)
    }
}
