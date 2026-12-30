//
// Copyright © 2026 Alexander Romanov
// SecuritySettingsEntranceView.swift, created on 30.12.2026
//

import OversizeLocalizable
import OversizeServices
import OversizeUI
import SwiftUI

struct SecuritySettingsEntranceView: View {
    enum Action {
        case changeBiometric(Bool)
        case changePINCode(Bool)
        case updatePINCode
    }

    let viewState: SecuritySettingsViewState
    let onAction: (Action) -> Void

    var body: some View {
        Section(L10n.Settings.entrance) {
            if viewState.isBiometricAvailable {
                Switch(isOn: Binding(
                    get: { viewState.biometricEnabled },
                    set: { onAction(.changeBiometric($0)) }
                )) {
                    Row(viewState.biometricType.rawValue) {
                        biometricIcon
                    }
                }
            }

            if viewState.isPINCodeAvailable {
                Switch(isOn: Binding(
                    get: { viewState.pinCodeEnabled },
                    set: { onAction(.changePINCode($0)) }
                )) {
                    Row(L10n.Security.pinCode) {
                        Image.Security.lock.icon()
                    }
                }

                if viewState.isPINCodeSet {
                    Row(L10n.Security.changePINCode) {
                        onAction(.updatePINCode)
                    }
                    .navigatable()
                }
            }
        }
    }

    private var biometricIcon: some View {
        Image(systemName: biometricImageName)
            .foregroundColor(Color.onBackgroundPrimary)
            #if os(macOS)
            .font(.system(size: 16, weight: .semibold))
            #else
            .font(.system(size: 20, weight: .semibold))
            #endif
            .frame(width: 24, height: 24, alignment: .center)
    }

    private var biometricImageName: String {
        switch viewState.biometricType {
        case .none:
            ""
        case .touchID:
            "touchid"
        case .faceID:
            "faceid"
        case .opticID:
            "opticid"
        }
    }
}

#Preview {
    SecuritySettingsEntranceView(viewState: .init(input: nil)) { _ in }
}
