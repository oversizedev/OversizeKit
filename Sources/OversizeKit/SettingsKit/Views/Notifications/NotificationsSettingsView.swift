//
// Copyright © 2026 Alexander Romanov
// NotificationsSettingsView.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeLocalizable
import OversizeNavigation
import OversizeUI
import SwiftUI

@View(module: NotificationsSettings.self)
public struct NotificationsSettingsView: ViewProtocol {
    @Environment(\.openURL) private var openURL

    public var body: some View {
        NavigationLayout(L10n.Settings.notifications) {
            if viewState.isNotificationsSwitchAvailable {
                Section {
                    Switch(L10n.Settings.notifications, isOn: Binding(
                        get: { viewState.notificationEnabled },
                        set: { reducer(.onChangeNotifications(isEnabled: $0)) }
                    ))
                }
            }
            #if !os(tvOS)
            if viewState.isSaleNotificationsAvailable {
                SaleNotificationsSection(isEnabled: viewState.saleNotificationsEnabled) {
                    reducer(.onChangeSaleNotifications(isEnabled: $0))
                }
                .disabled(viewState.isSaleNotificationsDisabled)
            }
            #endif
        }
        .listLayoutStyle(.insetGrouped)
        .task { reducer(.onAppear) }
        .alert("Notifications are turned off", isPresented: $viewState.isAccessDeniedAlertPresented) {
            if let systemSettingsURL {
                Button("Open Settings") {
                    openURL(systemSettingsURL)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Allow notifications in the system settings to hear about sales.")
        }
    }

    private var systemSettingsURL: URL? {
        #if os(iOS)
        URL(string: UIApplication.openNotificationSettingsURLString)
        #elseif os(macOS)
        URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension")
        #else
        nil
        #endif
    }
}

#Preview {
    NotificationsSettings.build()
}
