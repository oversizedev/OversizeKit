//
// Copyright © 2026 Alexander Romanov
// SettingsGeneralSection.swift, created on 30.12.2026
//

import OversizeLocalizable
import OversizeServices
import OversizeStoreService
import OversizeUI
import SwiftUI

struct SettingsGeneralSection<AppSection: View>: View {
    @Environment(\.iconStyle) private var iconStyle: IconStyle

    let appSection: AppSection
    let onOpen: (SettingsDestinations) -> Void

    var body: some View {
        Section("General") {
            if FeatureFlags.app.appearance.valueOrFalse {
                row(L10n.Settings.apperance, icon: .appearance, destination: .appearance)
            }

            if FeatureFlags.app.сloudKit.valueOrFalse || FeatureFlags.app.healthKit.valueOrFalse {
                row(L10n.Title.synchronization, icon: .sync, destination: .sync)
            }

            if isSecurityAvailable {
                row(L10n.Security.title, icon: .security, destination: .security)
            }

            if isSoundsAvailable || isVibrationAvailable {
                row(
                    soundsAndVibrationTitle,
                    icon: isSoundsAvailable ? .sounds : .vibration,
                    destination: .soundAndVibration
                )
            }

            if isNotificationsAvailable {
                row(L10n.Settings.notifications, icon: .notifications, destination: .notifications)
            }

            appSection
        }
    }

    private func row(_ title: String, icon: SettingsIcon, destination: SettingsDestinations) -> some View {
        Row(title) {
            onOpen(destination)
        } leading: {
            icon.image(iconStyle).icon()
        }
        .navigatable()
    }

    private var isSecurityAvailable: Bool {
        FeatureFlags.secure.faceID.valueOrFalse
            || FeatureFlags.secure.lookscreen.valueOrFalse
            || FeatureFlags.secure.blurMinimize.valueOrFalse
    }

    private var isSoundsAvailable: Bool {
        FeatureFlags.app.sounds.valueOrFalse
    }

    private var isVibrationAvailable: Bool {
        FeatureFlags.app.vibration.valueOrFalse
    }

    private var isNotificationsAvailable: Bool {
        #if os(tvOS)
        FeatureFlags.app.notifications.valueOrFalse
        #else
        FeatureFlags.app.notifications.valueOrFalse || StoreConfiguration.isStoreAvailable
        #endif
    }

    private var soundsAndVibrationTitle: String {
        if isSoundsAvailable, isVibrationAvailable {
            L10n.Settings.soundsAndVibration
        } else if isSoundsAvailable {
            L10n.Settings.sounds
        } else {
            L10n.Settings.vibration
        }
    }
}

#Preview {
    SettingsGeneralSection(appSection: Row("App settings")) { _ in }
}
