//
// Copyright © 2026 Alexander Romanov
// SoundsAndVibrationsSettingsViewModel.swift, created on 30.12.2026
//

import FactoryKit
import OversizeArchitecture
import OversizeServices

@ViewModel(module: SoundsAndVibrationsSettings.self)
public actor SoundsAndVibrationsSettingsViewModel: ViewModelProtocol {
    @Injected(\.settingsService) private var settingsService: SettingsServiceProtocol

    func onAppear() async {
        let soundsEnabled = await settingsService.soundsEnabled
        let vibrationEnabled = await settingsService.vibrationEnabled
        await state.update {
            $0.soundsEnabled = soundsEnabled
            $0.vibrationEnabled = vibrationEnabled
        }
    }

    func onChangeSounds(isEnabled: Bool) async {
        await state.update { $0.soundsEnabled = isEnabled }
        await settingsService.setSoundsEnabled(isEnabled)
    }

    func onChangeVibration(isEnabled: Bool) async {
        await state.update { $0.vibrationEnabled = isEnabled }
        await settingsService.setVibrationEnabled(isEnabled)
    }
}
