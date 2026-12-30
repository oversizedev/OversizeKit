//
// Copyright © 2026 Alexander Romanov
// SetPINCode.swift, created on 30.12.2026
//

import OversizeArchitecture

@Module
public enum SetPINCode: ModuleProtocol {}

public enum PINCodeAction: Identifiable, Sendable {
    case set, update
    public var id: Int {
        hashValue
    }
}

public enum SetPINCodeStep: Sendable {
    case oldPINField, newPINField, confirmNewPINField
}

public struct SetPINCodeInput: Sendable {
    public let action: PINCodeAction

    public init(action: PINCodeAction) {
        self.action = action
    }
}

public struct SetPINCodeOutput: Sendable {}
