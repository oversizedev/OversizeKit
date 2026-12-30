//
// Copyright © 2026 Alexander Romanov
// SecuritySettingsAdditionalView.swift, created on 30.12.2026
//

import OversizeLocalizable
import OversizeUI
import SwiftUI

struct SecuritySettingsAdditionalView: View {
    enum Action {
        case changeBlurMinimize(Bool)
        case changeFastEnter(Bool)
        case changeAppLockTimeout(TimeInterval)
    }

    let viewState: SecuritySettingsViewState
    let onAction: (Action) -> Void

    private let timeouts: [TimeInterval] = [60, 120, 300, 600]

    var body: some View {
        Section(L10n.Settings.additionally) {
            if viewState.isBlurMinimizeAvailable {
                Switch(isOn: Binding(
                    get: { viewState.blurMinimizeEnabled },
                    set: { onAction(.changeBlurMinimize($0)) }
                )) {
                    Row(L10n.Security.blurMinimize)
                        .premium()
                }
                .onPremiumTap()
            }

            if viewState.isPINCodeAvailable {
                Switch(isOn: Binding(
                    get: { viewState.fastEnter },
                    set: { onAction(.changeFastEnter($0)) }
                )) {
                    Row("Fast enter")
                }
            }

            if viewState.fastEnter {
                Row("Time to enter", trailing: {
                    timeoutPicker
                })
                .navigatable()
            }
        }
    }

    private var timeoutPicker: some View {
        Picker("", selection: Binding(
            get: { viewState.appLockTimeout },
            set: { onAction(.changeAppLockTimeout($0)) }
        )) {
            ForEach(timeouts, id: \.self) { timeout in
                Text("\(Int(timeout / 60)) \(L10n.Time.mins)")
                    .tag(timeout)
            }
        }
        #if !os(macOS)
        .pickerStyle(.navigationLink)
        #endif
        .labelsHidden()
        .clipped()
    }
}

#Preview {
    SecuritySettingsAdditionalView(viewState: .init(input: nil)) { _ in }
}
