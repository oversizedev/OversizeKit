//
// Copyright © 2026 Alexander Romanov
// ThemeSettingsBorders.swift, created on 30.12.2026
//

import OversizeUI
import SwiftUI

extension ThemeSettings {
    var allBorders: Binding<Bool> {
        Binding(
            get: { self.borderApp },
            set: { isEnabled in
                self.borderApp = isEnabled
                self.borderSurface = isEnabled
                self.borderButtons = isEnabled
                self.borderControls = isEnabled
                self.borderTextFields = isEnabled
            }
        )
    }
}
