//
// Copyright © 2026 Alexander Romanov
// SetPINCodeViewState.swift, created on 30.12.2026
//

import Observation
import OversizeArchitecture

@Observable
public final class SetPINCodeViewState: ViewStateProtocol {
    let action: PINCodeAction
    var step: SetPINCodeStep
    var authState: LockscreenViewState = .locked
    var errorText: String = ""
    var oldPINCode: String = ""
    var newPINCode: String = ""
    var confirmedPINCode: String = ""
    var isDismissed: Bool = false

    public init(input: SetPINCode.Input?) {
        action = input?.action ?? .set
        step = action == .update ? .oldPINField : .newPINField
    }
}
