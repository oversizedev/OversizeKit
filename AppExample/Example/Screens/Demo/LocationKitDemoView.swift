//
// Copyright © 2026 Alexander Romanov
// LocationKitDemoView.swift, created on 19.09.2026
//

import CoreLocation
import OversizeLocationKit
import OversizeUI
import SwiftUI

struct LocationKitDemoView: View {
    @State private var address: String?
    @State private var location: CLLocationCoordinate2D?
    @State private var isShowAddressPicker = false

    private let demoLocation = CLLocationCoordinate2D(latitude: 37.334_886, longitude: -122.008_988)

    var body: some View {
        Layout("Location") {
            Section("Field") {
                AddressField("Address", address: $address, location: $location)
                    .padding(.medium)
            }

            Section("Screens") {
                Row("Address picker", subtitle: address) {
                    isShowAddressPicker = true
                } leading: {
                    Image(systemName: "mappin.and.ellipse")
                }
                .navigatable()
                .buttonStyle(.row)
            }

            Section("Map") {
                MapCoordinateView(location ?? demoLocation, annotation: address ?? "Apple Park")
                    .frame(height: 240)
                    .padding(.medium)
            }
        }
        .listLayoutStyle(.insetGrouped)
        .sheet(isPresented: $isShowAddressPicker) {
            NavigationStack {
                AddressPicker(address: $address, location: $location)
            }
        }
    }
}

#Preview {
    NavigationStack {
        LocationKitDemoView()
    }
    .appEnvironment()
}
