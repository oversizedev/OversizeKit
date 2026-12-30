//
// Copyright © 2026 Alexander Romanov
// SettingsSupportSection.swift, created on 30.12.2026
//

import OversizeLocalizable
import OversizeServices
import OversizeUI
import SwiftUI

struct SettingsSupportSection: View {
    @Environment(\.iconStyle) private var iconStyle: IconStyle

    let onOpen: (SettingsDestinations) -> Void

    var body: some View {
        Section(L10n.Settings.supportSection) {
            row("Get help", icon: .help, destination: .support)
            row("Send feedback", icon: .chat, destination: .feedback)

            if Info.App.appStoreId != nil, Info.App.version?.isFirstVersion == false {
                row("What's New", icon: .updates, destination: .appUpdates)
            }
        }
    }

    private func row(_ title: String, icon: SettingsIcon, destination: SettingsDestinations) -> some View {
        Row(title) {
            onOpen(destination)
        } leading: {
            icon.image(iconStyle).icon()
        }
        .navigatable()
        .buttonStyle(.row)
    }
}

#Preview {
    SettingsSupportSection { _ in }
}
