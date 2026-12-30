//
// Copyright © 2026 Alexander Romanov
// SetPINCodeViewModel.swift, created on 30.12.2026
//

import FactoryKit
import OversizeArchitecture
import OversizeLocalizable
import OversizeServices

@ViewModel(module: SetPINCode.self)
public actor SetPINCodeViewModel: ViewModelProtocol {
    @Injected(\.settingsService) private var settingsService: SettingsServiceProtocol

    func onEnterOldPINCode() async {
        let currentPINCode = await settingsService.getPINCode()
        guard await state.oldPINCode == currentPINCode else {
            await state.update {
                $0.oldPINCode = ""
                $0.authState = .error
                $0.errorText = L10n.Security.invalidCurrentPINCode
            }
            await TapticEngine.error.vibrate()
            return
        }
        await state.update { $0.step = .newPINField }
        await TapticEngine.soft.vibrate()
    }

    func onEnterNewPINCode() async {
        await state.update { $0.step = .confirmNewPINField }
        await TapticEngine.soft.vibrate()
    }

    func onConfirmNewPINCode() async {
        let newPINCode = await state.newPINCode
        guard await state.confirmedPINCode == newPINCode else {
            await restartNewPINCode(
                errorText: state.action == .update ? L10n.Security.newPINNotMatch : L10n.Security.pinNotMatch
            )
            return
        }
        let oldPINCode = await state.action == .update ? state.oldPINCode : settingsService.getPINCode()
        guard await settingsService.updatePINCode(oldPIN: oldPINCode, newPIN: newPINCode) else {
            await restartNewPINCode(errorText: "Save error")
            return
        }
        await settingsService.setPinCodeEnabled(true)
        await TapticEngine.success.vibrate()
        await state.update { $0.isDismissed = true }
    }

    func onTapClose() async {
        await state.update { $0.isDismissed = true }
    }

    private func restartNewPINCode(errorText: String) async {
        await state.update {
            $0.step = .newPINField
            $0.newPINCode = ""
            $0.confirmedPINCode = ""
            $0.authState = .error
            $0.errorText = errorText
        }
        await TapticEngine.error.vibrate()
    }
}
