//
// Copyright © 2026 Alexander Romanov
// SettingsServiceMock.swift, created on 30.12.2026
//

import Foundation
import OversizeServices

actor SettingsServiceMock: SettingsServiceProtocol {
    private(set) var notificationEnabled = false
    private(set) var soundsEnabled = false
    private(set) var vibrationEnabled = false
    private(set) var cloudKitEnabled = false
    private(set) var cloudKitCVVEnabled = false
    private(set) var healthKitEnabled = false
    private(set) var pinCodeEnabled = false
    private(set) var blurMinimizeEnabled = false
    private(set) var fastEnter = false
    private(set) var biometricEnabled = false
    private(set) var appLockTimeout: TimeInterval = 60
    private var storedPINCode: String
    private let isBiometricConfirmed: Bool

    init(pinCode: String = "", isBiometricConfirmed: Bool = true) {
        storedPINCode = pinCode
        self.isBiometricConfirmed = isBiometricConfirmed
    }

    func setNotificationEnabled(_ isEnabled: Bool) {
        notificationEnabled = isEnabled
    }

    func setSoundsEnabled(_ isEnabled: Bool) {
        soundsEnabled = isEnabled
    }

    func setVibrationEnabled(_ isEnabled: Bool) {
        vibrationEnabled = isEnabled
    }

    func setCloudKitEnabled(_ isEnabled: Bool) {
        cloudKitEnabled = isEnabled
    }

    func setCloudKitCVVEnabled(_ isEnabled: Bool) {
        cloudKitCVVEnabled = isEnabled
    }

    func setHealthKitEnabled(_ isEnabled: Bool) {
        healthKitEnabled = isEnabled
    }

    func setPinCodeEnabled(_ isEnabled: Bool) {
        pinCodeEnabled = isEnabled
    }

    func setBlurMinimizeEnabled(_ isEnabled: Bool) {
        blurMinimizeEnabled = isEnabled
    }

    func setFastEnter(_ isEnabled: Bool) {
        fastEnter = isEnabled
    }

    func setAppLockTimeout(_ timeout: TimeInterval) {
        appLockTimeout = timeout
    }

    func getPINCode() -> String {
        storedPINCode
    }

    func setPINCode(pin: String) {
        storedPINCode = pin
    }

    func updatePINCode(oldPIN: String, newPIN: String) -> Bool {
        guard oldPIN == storedPINCode else { return false }
        storedPINCode = newPIN
        return true
    }

    func isSetPinCode() -> Bool {
        !storedPINCode.isEmpty
    }

    func biometricChange(_ newState: Bool) async -> Bool {
        guard isBiometricConfirmed else { return false }
        biometricEnabled = newState
        return true
    }
}
