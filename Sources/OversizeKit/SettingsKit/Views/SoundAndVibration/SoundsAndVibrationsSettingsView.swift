//
// Copyright © 2026 Alexander Romanov
// SoundsAndVibrationsSettingsView.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeLocalizable
import OversizeNavigation
import OversizeUI
import SwiftUI

@View(module: SoundsAndVibrationsSettings.self)
public struct SoundsAndVibrationsSettingsView: ViewProtocol {
    @Environment(\.iconStyle) private var iconStyle: IconStyle

    public var body: some View {
        NavigationLayout(viewState.title) {
            Section {
                if viewState.isSoundsAvailable {
                    Switch(isOn: Binding(
                        get: { viewState.soundsEnabled },
                        set: { reducer(.onChangeSounds(isEnabled: $0)) }
                    )) {
                        Row(L10n.Settings.sounds) {
                            Icon(Image.Base.volumeUp)
                        }
                    }
                }

                if viewState.isVibrationAvailable {
                    Switch(isOn: Binding(
                        get: { viewState.vibrationEnabled },
                        set: { reducer(.onChangeVibration(isEnabled: $0)) }
                    )) {
                        Row(L10n.Settings.vibration) {
                            vibrationIcon.icon()
                        }
                    }
                }
            }
        }
        .listLayoutStyle(.insetGrouped)
        .task { reducer(.onAppear) }
    }

    private var vibrationIcon: Image {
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

#Preview {
    SoundsAndVibrationsSettings.build()
}
