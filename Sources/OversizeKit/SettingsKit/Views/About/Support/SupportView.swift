//
// Copyright © 2026 Alexander Romanov
// SupportView.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeLocalizable
import OversizeNavigation
import OversizeResources
import OversizeServices
import OversizeUI
import SwiftUI

@View(module: Support.self)
public struct SupportView: ViewProtocol {
    public var body: some View {
        NavigationLayout(L10n.Settings.supportSection) {
            Section {
                if let mailContact = viewState.mailContact {
                    SettingsMailRow(title: "Contact Us", contact: mailContact) {
                        reducer(.onTapMail($0))
                    }
                }

                if let telegramChatId = Info.App.telegramChatId, !telegramChatId.isEmpty, let url = Info.App.telegramChatUrl {
                    SettingsTelegramRow(url: url)
                }
            }

            Section {
                Illustration.Objects.search
                    .resizable()
                    .scaledToFit()
                    .frame(width: 156, height: 156)
                    .padding(.vertical, .medium)
            }
            .sectionBackgroundStyle(.plain)
        }
        .listLayoutStyle(.insetGrouped)
        .toolbarTitleDisplayMode(.inline)
        .navigationOpen($viewState.destination)
    }
}

#Preview {
    Support.build()
}
