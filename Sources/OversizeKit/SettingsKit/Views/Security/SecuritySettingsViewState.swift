//
// Copyright © 2026 Alexander Romanov
// SecuritySettingsViewState.swift, created on 30.12.2026
//

import Foundation
import Observation
import OversizeArchitecture
import OversizeServices

@Observable
public final class SecuritySettingsViewState: ViewStateProtocol {
    var biometricType: BiometricType = .none
    var isBiometricSupported: Bool = false
    var biometricEnabled: Bool = false
    var pinCodeEnabled: Bool = false
    var isPINCodeSet: Bool = false
    var blurMinimizeEnabled: Bool = false
    var fastEnter: Bool = false
    var appLockTimeout: TimeInterval = 60
    var destination: SettingsDestinations?

    var isBiometricAvailable: Bool {
        FeatureFlags.secure.faceID.valueOrFalse && isBiometricSupported
    }

    var isPINCodeAvailable: Bool {
        FeatureFlags.secure.lookscreen.valueOrFalse
    }

    var isBlurMinimizeAvailable: Bool {
        FeatureFlags.secure.blurMinimize.valueOrFalse
    }

    public init(input _: SecuritySettings.Input?) {}
}
