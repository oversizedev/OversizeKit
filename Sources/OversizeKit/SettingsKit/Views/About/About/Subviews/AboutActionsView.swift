//
// Copyright © 2026 Alexander Romanov
// AboutActionsView.swift, created on 30.12.2026
//

import OversizeLocalizable
import OversizeServices
import OversizeUI
import SwiftUI

struct AboutActionsView: View {
    enum Action {
        case suggestIdea
        case share
    }

    @Environment(\.iconStyle) private var iconStyle: IconStyle

    let isMailAvailable: Bool
    let onAction: (Action) -> Void

    var body: some View {
        Section {
            if let reviewUrl = Info.App.appStoreReviewUrl, let appName = Info.App.name {
                Link(destination: reviewUrl) {
                    Row("Rate \(appName) on App Store") {
                        SettingsIcon.rate.image(iconStyle).icon()
                    }
                }
                .buttonStyle(.row)
            }

            #if os(iOS)
            if isMailAvailable {
                Row(L10n.About.suggestIdea) {
                    onAction(.suggestIdea)
                } leading: {
                    SettingsIcon.idea.image(iconStyle).icon()
                }
                .buttonStyle(.row)
            }

            if Info.App.appStoreUrl != nil {
                Row(L10n.Settings.shareApplication) {
                    onAction(.share)
                } leading: {
                    SettingsIcon.share.image(iconStyle).icon()
                }
            }
            #endif
        }
    }
}

#Preview {
    AboutActionsView(isMailAvailable: true) { _ in }
}
