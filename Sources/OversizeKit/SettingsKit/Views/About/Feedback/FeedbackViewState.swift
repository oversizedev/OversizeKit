//
// Copyright © 2026 Alexander Romanov
// FeedbackViewState.swift, created on 30.12.2026
//

import Observation
import OversizeArchitecture

@Observable
public final class FeedbackViewState: ViewStateProtocol {
    let mailContact: SettingsMailContact?
    var destination: SettingsDestinations?

    public init(input _: Feedback.Input?) {
        mailContact = .current(subject: "Feedback")
    }
}
