//
// Copyright © 2026 Alexander Romanov
// SupportViewState.swift, created on 30.12.2026
//

import Observation
import OversizeArchitecture

@Observable
public final class SupportViewState: ViewStateProtocol {
    let mailContact: SettingsMailContact?
    var destination: SettingsDestinations?

    public init(input _: Support.Input?) {
        mailContact = .current(subject: "Support")
    }
}
