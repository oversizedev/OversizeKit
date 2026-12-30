//
// Copyright © 2022 Alexander Romanov
// NotificationsSettingsView.swift
//

import FactoryKit
import OversizeLocalizable
import OversizeNavigation
import OversizeServices
import OversizeStoreService
import OversizeUI
import SwiftUI

// swiftlint:disable line_length

public struct NotificationsSettingsView: View {
    @StateObject var settingsService = SettingsService()
    #if !os(tvOS)
    @Injected(\.saleNotificationService) private var saleNotificationService: SaleNotificationService
    #endif

    public init() {}

    public var body: some View {
        NavigationLayout(L10n.Settings.notifications) {
            if FeatureFlags.app.notifications.valueOrFalse || !StoreConfiguration.isStoreAvailable {
                soundsAndVibrations
            }
            #if !os(tvOS)
            if StoreConfiguration.isStoreAvailable {
                SaleNotificationsSection()
                    .disabled(FeatureFlags.app.notifications.valueOrFalse && !settingsService.notificationEnabled)
            }
            #endif
        }
        .listLayoutStyle(.insetGrouped)
        #if !os(tvOS)
        .onChange(of: settingsService.notificationEnabled) { _, _ in
            Task { await saleNotificationService.sync() }
        }
        #endif
    }
}

extension NotificationsSettingsView {
    private var soundsAndVibrations: some View {
        Section {
            Switch(L10n.Settings.notifications, isOn: $settingsService.notificationEnabled)
        }
    }
}
