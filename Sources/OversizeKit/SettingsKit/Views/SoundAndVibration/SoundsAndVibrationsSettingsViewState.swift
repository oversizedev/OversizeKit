//
// Copyright © 2026 Alexander Romanov
// SoundsAndVibrationsSettingsViewState.swift, created on 30.12.2026
//

import Observation
import OversizeArchitecture
import OversizeLocalizable
import OversizeServices

@Observable
public final class SoundsAndVibrationsSettingsViewState: ViewStateProtocol {
    var soundsEnabled: Bool = false
    var vibrationEnabled: Bool = true

    var isSoundsAvailable: Bool {
        FeatureFlags.app.sounds.valueOrFalse
    }

    var isVibrationAvailable: Bool {
        FeatureFlags.app.vibration.valueOrFalse
    }

    var title: String {
        switch (isSoundsAvailable, isVibrationAvailable) {
        case (true, true): L10n.Settings.soundsAndVibration
        case (true, false): L10n.Settings.sounds
        case (false, true): L10n.Settings.vibration
        case (false, false): ""
        }
    }

    public init(input _: SoundsAndVibrationsSettings.Input?) {}
}
