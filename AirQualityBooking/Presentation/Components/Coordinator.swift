import Foundation
import GoogleMaps


extension GoogleMapView {

    final class Coordinator:
    NSObject,
    GMSMapViewDelegate {

        private let parent:
        GoogleMapView

        init(
            _ parent: GoogleMapView
        ) {
            self.parent = parent
        }

        func mapView(
            _ mapView: GMSMapView,
            idleAt position: GMSCameraPosition
        ) {

            parent.latitude =
            position.target.latitude

            parent.longitude =
            position.target.longitude

            parent.onCameraIdle(
                position.target.latitude,
                position.target.longitude
            )
        }
    }
}

