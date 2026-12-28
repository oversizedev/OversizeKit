//
// Copyright © 2022 Alexander Romanov
// NotificationsSettingsView.swift
//

import OversizeLocalizable
import OversizeNavigation
import OversizeServices
import OversizeUI
import SwiftUI

// swiftlint:disable line_length

public struct NotificationsSettingsView: View {
    @StateObject var settingsService = SettingsService()

    public init() {}

    public var body: some View {
        NavigationLayout(L10n.Settings.notifications) {
            soundsAndVibrations
        }
        .listLayoutStyle(.insetGrouped)
    }
}

extension NotificationsSettingsView {
    private var soundsAndVibrations: some View {
        Section {
            Switch(L10n.Settings.notifications, isOn: $settingsService.notificationEnabled)
        }
    }
}
