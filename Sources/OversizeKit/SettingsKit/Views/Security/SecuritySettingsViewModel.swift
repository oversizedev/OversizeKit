//
// Copyright © 2026 Alexander Romanov
// SecuritySettingsViewModel.swift, created on 30.12.2026
//

import FactoryKit
import Foundation
import OversizeArchitecture
import OversizeServices

@ViewModel(module: SecuritySettings.self)
public actor SecuritySettingsViewModel: ViewModelProtocol {
    @Injected(\.settingsService) private var settingsService: SettingsServiceProtocol
    @Injected(\.biometricService) private var biometricService: BiometricServiceProtocol

    func onAppear() async {
        let biometricType = biometricService.biometricType
        let isBiometricSupported = biometricService.checkIfBioMetricAvailable()
        let biometricEnabled = await settingsService.biometricEnabled
        let blurMinimizeEnabled = await settingsService.blurMinimizeEnabled
        let fastEnter = await settingsService.fastEnter
        let appLockTimeout = await settingsService.appLockTimeout
        await state.update {
            $0.biometricType = biometricType
            $0.isBiometricSupported = isBiometricSupported
            $0.biometricEnabled = biometricEnabled
            $0.blurMinimizeEnabled = blurMinimizeEnabled
            $0.fastEnter = fastEnter
            $0.appLockTimeout = appLockTimeout
        }
        await refreshPINCode()
    }

    func onChangeStoredPINCode() async {
        await refreshPINCode()
    }

    func onChangeBiometric(isEnabled: Bool) async {
        await state.update { $0.biometricEnabled = isEnabled }
        await settingsService.biometricChange(isEnabled)
        let biometricEnabled = await settingsService.biometricEnabled
        await state.update { $0.biometricEnabled = biometricEnabled }
    }

    func onChangePINCode(isEnabled: Bool) async {
        guard await settingsService.isSetPinCode() else {
            await state.update { $0.destination = .setPINCode }
            return
        }
        await state.update { $0.pinCodeEnabled = isEnabled }
        await settingsService.setPinCodeEnabled(isEnabled)
    }

    func onTapUpdatePINCode() async {
        await state.update { $0.destination = .updatePINCode }
    }

    func onChangeBlurMinimize(isEnabled: Bool) async {
        await state.update { $0.blurMinimizeEnabled = isEnabled }
        await settingsService.setBlurMinimizeEnabled(isEnabled)
    }

    func onChangeFastEnter(isEnabled: Bool) async {
        await state.update { $0.fastEnter = isEnabled }
        await settingsService.setFastEnter(isEnabled)
    }

    func onChangeAppLockTimeout(_ timeout: TimeInterval) async {
        await state.update { $0.appLockTimeout = timeout }
        await settingsService.setAppLockTimeout(timeout)
    }

    private func refreshPINCode() async {
        let pinCodeEnabled = await settingsService.pinCodeEnabled
        let isPINCodeSet = await settingsService.isSetPinCode()
        await state.update {
            $0.pinCodeEnabled = pinCodeEnabled
            $0.isPINCodeSet = isPINCodeSet
        }
    }
}
