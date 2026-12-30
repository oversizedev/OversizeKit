//
// Copyright © 2026 Alexander Romanov
// SecuritySettingsView.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeLocalizable
import OversizeNavigation
import OversizeServices
import OversizeUI
import SwiftUI

@View(module: SecuritySettings.self)
public struct SecuritySettingsView: ViewProtocol {
    @AppStorage(SettingsService.Keys.pinCodeEnabend) private var storedPINCodeEnabled = false

    public var body: some View {
        NavigationLayout(L10n.Security.title) {
            SecuritySettingsEntranceView(viewState: viewState, onAction: handle)
            SecuritySettingsAdditionalView(viewState: viewState, onAction: handle)
        }
        .listLayoutStyle(.insetGrouped)
        .task { reducer(.onAppear) }
        .onChange(of: storedPINCodeEnabled) { _, _ in
            reducer(.onChangeStoredPINCode)
        }
        .navigationOpen($viewState.destination)
    }

    private func handle(_ action: SecuritySettingsEntranceView.Action) {
        switch action {
        case let .changeBiometric(isEnabled):
            reducer(.onChangeBiometric(isEnabled: isEnabled))
        case let .changePINCode(isEnabled):
            reducer(.onChangePINCode(isEnabled: isEnabled))
        case .updatePINCode:
            reducer(.onTapUpdatePINCode)
        }
    }

    private func handle(_ action: SecuritySettingsAdditionalView.Action) {
        switch action {
        case let .changeBlurMinimize(isEnabled):
            reducer(.onChangeBlurMinimize(isEnabled: isEnabled))
        case let .changeFastEnter(isEnabled):
            reducer(.onChangeFastEnter(isEnabled: isEnabled))
        case let .changeAppLockTimeout(timeout):
            reducer(.onChangeAppLockTimeout(timeout))
        }
    }
}

#Preview {
    SecuritySettings.build()
        .appEnvironment()
}
