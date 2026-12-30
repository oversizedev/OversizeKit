//
// Copyright © 2026 Alexander Romanov
// AboutLinksView.swift, created on 30.12.2026
//

import OversizeLocalizable
import OversizeServices
import OversizeUI
import SwiftUI

struct AboutLinksView: View {
    enum Action {
        case openResources
        case openLink(URL)
    }

    let onAction: (Action) -> Void

    var body: some View {
        Section {
            Row("Our open resources") {
                onAction(.openResources)
            }
            .navigatable()

            if let privacyUrl = Info.App.privacyPolicyUrl {
                Row(L10n.Store.privacyPolicy) {
                    onAction(.openLink(privacyUrl))
                }
            }

            if let termsUrl = Info.App.termsOfUseUrl {
                Row(L10n.Store.termsOfUse) {
                    onAction(.openLink(termsUrl))
                }
            }
        }
    }
}

#Preview {
    AboutLinksView { _ in }
}
