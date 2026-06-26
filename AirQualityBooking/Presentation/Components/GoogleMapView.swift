import SwiftUI
import GoogleMaps

struct GoogleMapView:
UIViewRepresentable {

    @Binding var latitude: Double
    @Binding var longitude: Double

    let onCameraIdle:
    (Double, Double) -> Void

    func makeCoordinator() -> Coordinator {

        Coordinator(self)
    }

    func makeUIView(
        context: Context
    ) -> GMSMapView {

        let camera = GMSCameraPosition(
            latitude: latitude,
            longitude: longitude,
            zoom: 15
        )

        let map =
        GMSMapView(frame: .zero,
                   camera: camera)

        map.delegate = context.coordinator

        return map
    }

    func updateUIView(
        _ uiView: GMSMapView,
        context: Context
    ) {

    }
}

