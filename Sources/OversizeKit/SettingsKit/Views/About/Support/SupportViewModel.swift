//
// Copyright © 2026 Alexander Romanov
// SupportViewModel.swift, created on 30.12.2026
//

import OversizeArchitecture

@ViewModel(module: Support.self)
public actor SupportViewModel: ViewModelProtocol {
    func onTapMail(_ mail: SettingsMail) async {
        await state.update { $0.destination = mail.destination }
    }
}
