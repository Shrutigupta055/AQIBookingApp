import Foundation
import MapKit


extension AppleMapView {

    final class Coordinator:
    NSObject,
    MKMapViewDelegate {

        private let parent: AppleMapView
        var isUserInteracting = false

        init(
            _ parent: AppleMapView
        ) {
            self.parent = parent
        }

        func mapView(
            _ mapView: MKMapView,
            regionWillChangeAnimated animated: Bool
        ) {
            isUserInteracting = true
        }

        func mapView(
            _ mapView: MKMapView,
            regionDidChangeAnimated animated: Bool
        ) {
            isUserInteracting = false

            let center = mapView.centerCoordinate

            parent.latitude = center.latitude
            parent.longitude = center.longitude

            parent.onCameraIdle(
                center.latitude,
                center.longitude
            )
        }
    }
}
