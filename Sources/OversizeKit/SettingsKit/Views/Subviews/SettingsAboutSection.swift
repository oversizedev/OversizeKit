//
// Copyright © 2026 Alexander Romanov
// SettingsAboutSection.swift, created on 30.12.2026
//

import OversizeLocalizable
import OversizeUI
import SwiftUI

struct SettingsAboutSection: View {
    @Environment(\.iconStyle) private var iconStyle: IconStyle

    let onOpen: (SettingsDestinations) -> Void

    var body: some View {
        Section {
            Row(L10n.Settings.about) {
                onOpen(.about)
            } leading: {
                SettingsIcon.info.image(iconStyle).icon()
            }
            .navigatable()
        }
    }
}

#Preview {
    SettingsAboutSection { _ in }
}
