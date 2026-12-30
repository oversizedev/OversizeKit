//
// Copyright © 2026 Alexander Romanov
// ThemeSettingsBorders.swift, created on 30.12.2026
//

import OversizeUI

@MainActor
extension ThemeSettings {
    func setAllBorders(isEnabled: Bool) {
        borderSurface = isEnabled
        borderButtons = isEnabled
        borderControls = isEnabled
        borderTextFields = isEnabled
    }
}
