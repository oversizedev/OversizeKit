//
// Copyright © 2026 Alexander Romanov
// SettingsMailRow.swift, created on 30.12.2026
//

import OversizeUI
import SwiftUI

struct SettingsMailRow: View {
    @Environment(\.iconStyle) private var iconStyle: IconStyle

    let title: String
    let contact: SettingsMailContact
    let onCompose: (SettingsMail) -> Void

    var body: some View {
        switch contact {
        case let .compose(mail):
            Row(title) {
                onCompose(mail)
            } leading: {
                SettingsIcon.mail.image(iconStyle).icon()
            }
        case let .link(url):
            Link(destination: url) {
                Row(title) {
                    SettingsIcon.mail.image(iconStyle).icon()
                }
            }
            .buttonStyle(.row)
        }
    }
}

#Preview {
    SettingsMailRow(
        title: "Contact Us",
        contact: .compose(.init(recipient: "support@example.com", subject: "Support", content: "")),
        onCompose: { _ in }
    )
}
