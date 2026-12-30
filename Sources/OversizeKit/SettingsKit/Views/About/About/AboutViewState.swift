//
// Copyright © 2026 Alexander Romanov
// AboutViewState.swift, created on 30.12.2026
//

import Observation
import OversizeArchitecture
import OversizeCore
import OversizeNetwork

@Observable
public final class AboutViewState: ViewStateProtocol {
    var apps: LoadingState<[Components.Schemas.App]> = .idle
    let mail: SettingsMail?
    var presentedAppId: String?
    var isSharePresented: Bool = false
    var destination: SettingsDestinations?

    public init(input _: About.Input?) {
        if case let .compose(mail) = SettingsMailContact.current(subject: "Feedback") {
            self.mail = mail
        } else {
            mail = nil
        }
    }
}
