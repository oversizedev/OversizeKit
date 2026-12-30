//
// Copyright © 2026 Alexander Romanov
// NotificationsSettingsViewState.swift, created on 30.12.2026
//

import Observation
import OversizeArchitecture
import OversizeServices
import OversizeStoreService

@Observable
public final class NotificationsSettingsViewState: ViewStateProtocol {
    var notificationEnabled: Bool = false
    var saleNotificationsEnabled: Bool = false
    var isAccessDeniedAlertPresented: Bool = false

    var isNotificationsSwitchAvailable: Bool {
        FeatureFlags.app.notifications.valueOrFalse || !StoreConfiguration.isStoreAvailable
    }

    var isSaleNotificationsAvailable: Bool {
        StoreConfiguration.isStoreAvailable
    }

    var isSaleNotificationsDisabled: Bool {
        FeatureFlags.app.notifications.valueOrFalse && !notificationEnabled
    }

    public init(input _: NotificationsSettings.Input?) {}
}
