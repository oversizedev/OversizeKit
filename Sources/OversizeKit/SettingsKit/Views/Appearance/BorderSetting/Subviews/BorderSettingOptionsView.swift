//
// Copyright © 2026 Alexander Romanov
// BorderSettingOptionsView.swift, created on 30.12.2026
//

import OversizeUI
import SwiftUI

struct BorderSettingOptionsView: View {
    @Environment(\.theme) private var theme: ThemeSettings

    var body: some View {
        VStack(spacing: .small) {
            #if os(iOS) || os(macOS)
            size
            #endif

            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color.border)
                .padding(.horizontal, theme.borderSurface ? 0 : .medium)

            VStack(spacing: .zero) {
                Switch("Surface", isOn: theme.$borderSurface)
                Switch("Buttons", isOn: theme.$borderButtons)
                Switch("Text fields", isOn: theme.$borderTextFields)
                Switch("Other controls", isOn: theme.$borderControls)
            }
            .padding(.top, .xxxSmall)
            .padding(.vertical, .xxxSmall)
        }
    }

    #if os(iOS) || os(macOS)
    private var size: some View {
        Surface {
            VStack(spacing: .xxSmall) {
                HStack {
                    Text("Size")

                    Spacer()

                    Text(String(format: "%.1f", theme.borderSize) + " px")
                }
                .subheadline()
                .foregroundColor(.onSurfacePrimary)

                Slider(value: theme.$borderSize, in: 0.5 ... 2, step: 0.5)
            }
        }
        .surfaceStyle(.secondary)
        .surfaceContentMargins(.small)
        .padding(.horizontal, Space.medium)
        .padding(.bottom, .xxSmall)
    }
    #endif
}

#Preview {
    BorderSettingOptionsView()
}
