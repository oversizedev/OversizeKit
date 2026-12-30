//
// Copyright © 2026 Alexander Romanov
// SettingsMail.swift, created on 30.12.2026
//

import Foundation
import OversizeServices

public struct SettingsMail: Hashable, Sendable {
    let recipient: String
    let subject: String
    let content: String

    var url: URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = recipient
        components.queryItems = [
            URLQueryItem(name: "subject", value: subject),
            URLQueryItem(name: "body", value: content),
        ]
        return components.url
    }

    var destination: SettingsDestinations {
        .sendMail(to: recipient, subject: subject, content: content)
    }
}

@MainActor
extension SettingsMail {
    init?(subject: String) {
        guard let recipient = Info.Developer.email,
              let appVersion = Info.App.version,
              let appName = Info.App.name,
              let appBuild = Info.App.build,
              let systemVersion = Info.App.osVersion
        else { return nil }

        #if os(macOS)
        let device = systemVersion
        #else
        guard let deviceModel = Info.App.device else { return nil }
        let device = "\(deviceModel), \(systemVersion)"
        #endif

        self.init(
            recipient: recipient,
            subject: subject,
            content: """
            \n\n\n\n\n
            ————————————————
            App: \(appName) \(appVersion) (\(appBuild))
            Device: \(device)
            Locale: \(Info.App.localeIdentifier ?? "Not init")
            """
        )
    }
}
