//
// Copyright © 2022 Alexander Romanov
// SoundsAndVibrationsSettingsView.swift
//

import OversizeCore
import OversizeLocalizable
import OversizeNavigation
import OversizeServices
import OversizeUI
import SwiftUI

public struct SoundsAndVibrationsSettingsView: View {
    @Environment(\.iconStyle) var iconStyle: IconStyle
    @StateObject var settingsService = SettingsService()

    public init() {}

    public var body: some View {
        NavigationLayout(title) {
            soundsAndVibrations
        }
        .listLayoutStyle(.insetGrouped)
    }

    private var title: String {
        if FeatureFlags.app.sounds.valueOrFalse, FeatureFlags.app.vibration.valueOrFalse {
            L10n.Settings.soundsAndVibration
        } else if FeatureFlags.app.sounds.valueOrFalse, !FeatureFlags.app.vibration.valueOrFalse {
            L10n.Settings.sounds
        } else if !FeatureFlags.app.sounds.valueOrFalse, FeatureFlags.app.vibration.valueOrFalse {
            L10n.Settings.vibration
        } else {
            ""
        }
    }
}

extension SoundsAndVibrationsSettingsView {
    private var soundsAndVibrations: some View {
        Section {
            if FeatureFlags.app.sounds.valueOrFalse {
                Switch(isOn: $settingsService.soundsEnabled) {
                    Row(L10n.Settings.sounds) {
                        Icon(Image.Base.volumeUp)
                    }
                }
            }

            if FeatureFlags.app.vibration.valueOrFalse {
                Switch(isOn: $settingsService.vibrationEnabled) {
                    Row(L10n.Settings.vibration) {
                        vibrationIcon.icon()
                    }
                }
            }
        }
    }

    var vibrationIcon: Image {
        switch iconStyle {
        case .line:
            Image.Mobile.vibration
        case .fill:
            Image.Mobile.Vibration.fill
        case .twoTone:
            Image.Mobile.Vibration.twoTone
        }
    }
}
