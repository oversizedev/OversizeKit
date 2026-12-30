//
// Copyright © 2026 Alexander Romanov
// FeedbackViewModel.swift, created on 30.12.2026
//

import OversizeArchitecture

@ViewModel(module: Feedback.self)
public actor FeedbackViewModel: ViewModelProtocol {
    func onTapMail(_ mail: SettingsMail) async {
        await state.update { $0.destination = mail.destination }
    }
}
