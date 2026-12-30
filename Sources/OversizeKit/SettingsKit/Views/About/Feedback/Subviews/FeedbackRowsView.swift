//
// Copyright © 2026 Alexander Romanov
// FeedbackRowsView.swift, created on 30.12.2026
//

import OversizeLocalizable
import OversizeServices
import OversizeUI
import SwiftUI

struct FeedbackRowsView: View {
    @Environment(\.iconStyle) private var iconStyle: IconStyle

    let mailContact: SettingsMailContact?
    let onComposeMail: (SettingsMail) -> Void

    var body: some View {
        if let reviewUrl = Info.App.appStoreReviewUrl {
            Link(destination: reviewUrl) {
                Row(L10n.Settings.feedbakAppStore) {
                    SettingsIcon.appStore.image(iconStyle).icon()
                }
            }
            .buttonStyle(.row)
        }

        if let mailContact {
            SettingsMailRow(
                title: L10n.Settings.feedbakAuthor,
                contact: mailContact,
                onCompose: onComposeMail
            )
        }

        if let telegramChatId = Info.App.telegramChatId, !telegramChatId.isEmpty, let url = Info.App.telegramChatUrl {
            SettingsTelegramRow(url: url)
        }
    }
}

#Preview {
    FeedbackRowsView(mailContact: nil) { _ in }
}
