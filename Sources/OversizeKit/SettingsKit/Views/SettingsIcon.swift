//
// Copyright © 2026 Alexander Romanov
// SettingsIcon.swift, created on 30.12.2026
//

import OversizeResources
import OversizeUI
import SwiftUI

enum SettingsIcon {
    case font
    case border
    case radius

    func image(_ style: IconStyle) -> Image {
        switch self {
        case .font:
            switch style {
            case .line: Image.Editor.Font.square
            case .fill: Image.Editor.Font.Square.fill
            case .twoTone: Image.Editor.Font.Square.TwoTone.fill
            }
        case .border:
            switch style {
            case .line: Image.Design.VerticalMirror.square
            case .fill: Image.Design.VerticalMirror.Square.fill
            case .twoTone: Image.Design.VerticalMirror.Square.TwoTone.fill
            }
        case .radius:
            switch style {
            case .line: Image.Design.path
            case .fill: Image.Design.Path.fill
            case .twoTone: Image.Design.Path.twoTone
            }
        }
    }
}
