//
// Copyright © 2026 Alexander Romanov
// AppearanceSettingAdvancedView.swift, created on 30.12.2026
//

import OversizeUI
import SwiftUI

struct AppearanceSettingAdvancedView: View {
    enum Action {
        case openFonts
        case openBorders
        case openRadius
    }

    @Environment(\.theme) private var theme: ThemeSettings
    @Environment(\.iconStyle) private var iconStyle: IconStyle

    let onAction: (Action) -> Void

    var body: some View {
        Section("Advanced settings") {
            Row("Fonts") {
                onAction(.openFonts)
            } leading: {
                SettingsIcon.font.image(iconStyle).icon()
            }
            .premium()
            .navigatable()
            .onPremiumTap()

            Switch(isOn: theme.$borderApp) {
                Row("Borders") {
                    onAction(.openBorders)
                } leading: {
                    SettingsIcon.border.image(iconStyle).icon()
                }
                .premium()
            }
            .onPremiumTap()
            .onChange(of: theme.borderApp) { _, isEnabled in
                theme.setAllBorders(isEnabled: isEnabled)
            }

            Row("Radius") {
                onAction(.openRadius)
            } leading: {
                SettingsIcon.radius.image(iconStyle).icon()
            }
            .premium()
            .navigatable()
            .onPremiumTap()
        }
    }
}

#Preview {
    AppearanceSettingAdvancedView { _ in }
}
