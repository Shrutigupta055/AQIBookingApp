import SwiftUI
import MapKit

struct AppleMapView: UIViewRepresentable {

    @Binding var latitude: Double
    @Binding var longitude: Double

    let onCameraIdle: (Double, Double) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> MKMapView {

        let mapView = MKMapView(frame: .zero)
        mapView.delegate = context.coordinator
        mapView.showsUserLocation = true

       
        mapView.setUserTrackingMode(.follow, animated: false)

        return mapView
    }

    func updateUIView(
        _ uiView: MKMapView,
        context: Context
    ) {
        guard !context.coordinator.isUserInteracting else { return }

        let newCenter = CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )
        let current = uiView.centerCoordinate
        let threshold = 0.0001

        guard abs(newCenter.latitude - current.latitude) > threshold ||
              abs(newCenter.longitude - current.longitude) > threshold
        else { return }

        
        if uiView.userTrackingMode != .none {
            uiView.setUserTrackingMode(.none, animated: false)
        }

        let region = MKCoordinateRegion(
            center: newCenter,
            latitudinalMeters: 1000,
            longitudinalMeters: 1000
        )
        uiView.setRegion(region, animated: true)
    }
}
