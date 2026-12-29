//
// Copyright © 2022 Alexander Romanov
// BorderSettingView.swift
//

import OversizeNavigation
import OversizeUI
import SwiftUI

public struct BorderSettingView: View {
    @Environment(\.theme) private var theme: ThemeSettings

    public init() {}

    public var body: some View {
        NavigationLayout("Borders in app") {
            settings
        }
        .listLayoutStyle(.insetGrouped)
    }

    private var settings: some View {
        Section {
            Toggle("Borders in app", isOn: theme.$borderApp)
                .onChange(of: theme.borderApp) { _, value in
                    theme.borderSurface = value
                    theme.borderButtons = value
                    theme.borderControls = value
                    theme.borderTextFields = value
                }
                .headline()
                .foregroundColor(.onSurfacePrimary)
                .padding(.horizontal, .medium)
                .padding(.vertical, .small)

            if theme.borderApp {
                VStack(spacing: .small) {
                    #if os(iOS) || os(macOS)
                    Surface {
                        VStack(spacing: .xxSmall) {
                            HStack {
                                Text("Size")
                                    .subheadline()
                                    .foregroundColor(.onSurfacePrimary)

                                Spacer()

                                Text(String(format: "%.1f", theme.borderSize) + " px")
                                    .subheadline()
                                    .foregroundColor(.onSurfacePrimary)
                            }

                            Slider(value: theme.$borderSize, in: 0.5 ... 2, step: 0.5)
                        }
                    }
                    .surfaceStyle(.secondary)
                    .surfaceContentMargins(.small)
                    .padding(.horizontal, Space.medium)
                    .padding(.bottom, .xxSmall)

                    #endif

                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(Color.border)
                        .padding(.horizontal, theme.borderSurface ? 0 : .medium)

                    VStack(spacing: .zero) {
                        Switch("Surface", isOn: theme.$borderSurface)

                        Switch("Buttons", isOn: theme.$borderSurface)

                        Switch("Text fields", isOn: theme.$borderSurface)

                        Switch("Other controls", isOn: theme.$borderSurface)

                    }.padding(.top, .xxxSmall)
                        .padding(.vertical, .xxxSmall)
                }
            }
        }
    }
}

#Preview {
    BorderSettingView()
        .previewPhones()
}
