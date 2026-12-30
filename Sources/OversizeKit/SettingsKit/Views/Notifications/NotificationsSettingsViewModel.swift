//
// Copyright © 2026 Alexander Romanov
// NotificationsSettingsViewModel.swift, created on 30.12.2026
//

import FactoryKit
import OversizeArchitecture
import OversizeServices

@ViewModel(module: NotificationsSettings.self)
public actor NotificationsSettingsViewModel: ViewModelProtocol {
    @Injected(\.settingsService) private var settingsService: SettingsServiceProtocol
    #if !os(tvOS)
    @Injected(\.saleNotificationService) private var saleNotificationService: SaleNotificationService
    #endif

    func onAppear() async {
        let notificationEnabled = await settingsService.notificationEnabled
        await state.update { $0.notificationEnabled = notificationEnabled }
        #if !os(tvOS)
        let saleNotificationsEnabled = await saleNotificationService.isEnabled
        await state.update { $0.saleNotificationsEnabled = saleNotificationsEnabled }
        #endif
    }

    func onChangeNotifications(isEnabled: Bool) async {
        await state.update { $0.notificationEnabled = isEnabled }
        await settingsService.setNotificationEnabled(isEnabled)
        #if !os(tvOS)
        await saleNotificationService.sync()
        #endif
    }

    func onChangeSaleNotifications(isEnabled: Bool) async {
        #if !os(tvOS)
        await state.update { $0.saleNotificationsEnabled = isEnabled }
        guard case .failure = await saleNotificationService.setEnabled(isEnabled) else { return }
        await state.update {
            $0.saleNotificationsEnabled = false
            $0.isAccessDeniedAlertPresented = true
        }
        #endif
    }
}
