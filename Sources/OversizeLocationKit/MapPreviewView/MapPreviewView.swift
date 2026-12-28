//
// Copyright © 2026 Alexander Romanov
// MapPreviewView.swift, created on 27.12.2026
//

import MapKit
import OversizeUI
import SwiftUI

public struct MapPreviewView: View {
    private let location: CLLocationCoordinate2D
    private let annotation: String?
    private let action: (() -> Void)?

    public init(location: CLLocationCoordinate2D, annotation: String? = nil, action: (() -> Void)? = nil) {
        self.location = location
        self.annotation = annotation
        self.action = action
    }

    public var body: some View {
        Surface(action: action) {
            Map(
                position: .constant(.region(MKCoordinateRegion(
                    center: location,
                    latitudinalMeters: 10000,
                    longitudinalMeters: 10000
                ))),
                interactionModes: []
            ) {
                Marker(annotation ?? "", coordinate: location)
            }
        }
        .surfaceClip()
        .surfaceContentMargins(.zero)
    }
}

#Preview {
    MapPreviewView(location: .init(latitude: 41.3874, longitude: 2.1686), annotation: "Barcelona")
        .frame(height: 200)
        .padding(.medium)
}
