//
// Copyright © 2026 Alexander Romanov
// SettingsTelegramRow.swift, created on 30.12.2026
//

import OversizeLocalizable
import OversizeUI
import SwiftUI

struct SettingsTelegramRow: View {
    @Environment(\.iconStyle) private var iconStyle: IconStyle

    let url: URL

    var body: some View {
        Link(destination: url) {
            Row(L10n.Settings.telegramChat) {
                SettingsIcon.telegram.image(iconStyle).icon()
            }
        }
        .buttonStyle(.row)
    }
}

#Preview {
    if let url = URL(string: "https://t.me/example") {
        SettingsTelegramRow(url: url)
    }
}
