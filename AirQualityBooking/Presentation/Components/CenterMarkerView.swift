import SwiftUI

struct CenterMarkerView: View {

    var body: some View {

        ZStack {
            Circle()
                .fill(.black)
                .frame(width: 56, height: 56)
                .shadow(color: .black.opacity(0.25), radius: 6, y: 3)

            Image(systemName: "mappin")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(.white)
        }
    }
}
