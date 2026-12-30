//
// Copyright © 2026 Alexander Romanov
// RadiusSettingView.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeNavigation
import OversizeUI
import SwiftUI

@View(module: RadiusSetting.self)
public struct RadiusSettingView: ViewProtocol {
    @Environment(\.theme) private var theme: ThemeSettings

    public var body: some View {
        NavigationLayout("Radius") {
            Section {
                #if os(iOS) || os(macOS)
                VStack(spacing: .xxSmall) {
                    HStack {
                        Text("Size")

                        Spacer()

                        Text(String(format: "%.0f", theme.radius) + " px")
                    }
                    .subheadline()
                    .foregroundColor(.onSurfacePrimary)

                    Slider(value: theme.$radius, in: 0 ... 12, step: 4)
                }
                .padding(.horizontal, Space.medium)
                .padding(.vertical, .xxSmall)
                #endif
            }
        }
        .listLayoutStyle(.insetGrouped)
    }
}

#Preview {
    RadiusSetting.build()
}
