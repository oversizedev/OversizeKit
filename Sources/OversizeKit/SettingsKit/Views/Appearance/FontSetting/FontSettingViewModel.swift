//
// Copyright © 2026 Alexander Romanov
// FontSettingViewModel.swift, created on 30.12.2026
//

import OversizeArchitecture

@ViewModel(module: FontSetting.self)
public actor FontSettingViewModel: ViewModelProtocol {
    func onChangeTab(_ tab: FontSettingTab) async {
        await state.update { $0.activeTab = tab }
    }
}
