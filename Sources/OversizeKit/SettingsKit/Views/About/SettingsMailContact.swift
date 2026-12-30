//
// Copyright © 2026 Alexander Romanov
// SettingsMailContact.swift, created on 30.12.2026
//

import Foundation
import OversizeServices
#if canImport(MessageUI)
import MessageUI
#endif

enum SettingsMailContact: Hashable {
    case compose(SettingsMail)
    case link(URL)

    @MainActor
    static func current(subject: String) -> SettingsMailContact? {
        #if os(iOS)
        if MFMailComposeViewController.canSendMail(), let mail = SettingsMail(subject: subject) {
            return .compose(mail)
        }
        return Info.Developer.emailUrl.map { .link($0) }
        #elseif os(macOS)
        return (SettingsMail(subject: subject)?.url ?? Info.Developer.emailUrl).map { .link($0) }
        #else
        return nil
        #endif
    }
}
