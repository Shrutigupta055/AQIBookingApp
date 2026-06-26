import SwiftUI
import GoogleMaps
import Combine

struct MapScreen: View {

    @StateObject
    var viewModel: MapViewModel

    @StateObject
    private var locationManager =
    LocationManager()

    @State private var latitude = 37.5665
    @State private var longitude = 126.9780

    var body: some View {

        ZStack {

            GoogleMapView(
                latitude: $latitude,
                longitude: $longitude
            ) { lat, lon in

                viewModel.updateAQI(
                    latitude: lat,
                    longitude: lon
                )
            }

            CenterMarkerView()

            VStack {

                HStack {

                    Spacer()

                    AQIBadgeView(
                        value: viewModel.currentAQI
                    )
                }

                Spacer()

                bottomView
            }
        }
        .onAppear {

            locationManager.requestPermission()
        }
        .onReceive(
            locationManager.$location
        ) { location in

            guard let location else {
                return
            }

            latitude = location.latitude
            longitude = location.longitude
        }
    }
}

extension MapScreen {

    private var bottomView: some View {

        VStack {

            Button {

            } label: {

                Text(
                    viewModel.locationA?.nickname ??
                    viewModel.locationA?.address ??
                    "A"
                )
            }

            Button {

            } label: {

                Text(
                    viewModel.locationB?.nickname ??
                    viewModel.locationB?.address ??
                    "B"
                )
            }

            Button {

                if viewModel.bookingState != .book {

                    viewModel.buttonTapped(
                        latitude: latitude,
                        longitude: longitude
                    )
                }

            } label: {

                Text(
                    viewModel.bookingState
                        .buttonTitle
                )
                .frame(maxWidth: .infinity)
                .padding()
                .background(.yellow)
            }
        }
        .padding()
        .background(.white)
    }
}

