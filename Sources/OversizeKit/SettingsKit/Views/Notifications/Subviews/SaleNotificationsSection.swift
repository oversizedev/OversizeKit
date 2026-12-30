//
// Copyright © 2026 Alexander Romanov
// SaleNotificationsSection.swift, created on 30.12.2026
//

#if !os(tvOS)
import FactoryKit
import OversizeNotificationService
import OversizeUI
import SwiftUI

struct SaleNotificationsSection: View {
    @Environment(\.openURL) private var openURL
    @Injected(\.localNotificationService) private var localNotificationService: LocalNotificationServiceProtocol
    @Injected(\.saleNotificationService) private var saleNotificationService: SaleNotificationService
    @AppStorage(SaleNotificationSettings.isEnabledKey) private var isEnabled = false
    @State private var isAccessDenied = false

    var body: some View {
        Section {
            Switch(isOn: Binding(get: { isEnabled }, set: { setEnabled($0) })) {
                Row(
                    "Offers and discounts",
                    subtitle: "Get a notification on the first day of a sale. You can turn it off at any time."
                )
            }
        }
        .alert("Notifications are turned off", isPresented: $isAccessDenied) {
            if let settingsURL {
                Button("Open Settings") {
                    openURL(settingsURL)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Allow notifications in the system settings to hear about sales.")
        }
    }

    private var settingsURL: URL? {
        #if os(iOS)
        URL(string: UIApplication.openNotificationSettingsURLString)
        #elseif os(macOS)
        URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension")
        #else
        nil
        #endif
    }

    private func setEnabled(_ isOn: Bool) {
        isEnabled = isOn
        Task {
            if isOn, case .failure = await localNotificationService.requestAccess() {
                isEnabled = false
                isAccessDenied = true
            }
            await saleNotificationService.sync()
        }
    }
}

#Preview {
    SaleNotificationsSection()
}
#endif
