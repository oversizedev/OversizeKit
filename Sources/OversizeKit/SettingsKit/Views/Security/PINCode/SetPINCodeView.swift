//
// Copyright © 2026 Alexander Romanov
// SetPINCodeView.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeLocalizable
import OversizeNavigation
import OversizeUI
import SwiftUI

@View(module: SetPINCode.self)
public struct SetPINCodeView: ViewProtocol {
    public var body: some View {
        lockscreen
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        reducer(.onTapClose)
                    } label: {
                        Image.Base.close.icon()
                    }
                }
            }
            .navigationBack($viewState.isDismissed, to: .presentation)
    }

    @ViewBuilder
    private var lockscreen: some View {
        switch viewState.step {
        case .oldPINField:
            LockscreenView(
                pinCode: $viewState.oldPINCode,
                state: $viewState.authState,
                title: L10n.Security.oldPINCode,
                errorText: viewState.errorText
            ) {
                reducer(.onEnterOldPINCode)
            }
        case .newPINField:
            LockscreenView(
                pinCode: $viewState.newPINCode,
                state: $viewState.authState,
                title: L10n.Security.newPINCode,
                errorText: viewState.errorText
            ) {
                reducer(.onEnterNewPINCode)
            }
        case .confirmNewPINField:
            LockscreenView(
                pinCode: $viewState.confirmedPINCode,
                state: $viewState.authState,
                title: L10n.Security.confirmPINCode,
                errorText: viewState.errorText
            ) {
                reducer(.onConfirmNewPINCode)
            }
        }
    }
}

#Preview {
    SetPINCode.build(input: .init(action: .set))
}
