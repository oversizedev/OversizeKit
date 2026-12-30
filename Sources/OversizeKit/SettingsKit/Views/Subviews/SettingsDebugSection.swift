//
// Copyright © 2026 Alexander Romanov
// SettingsDebugSection.swift, created on 30.12.2026
//

#if DEBUG
import OversizeUI
import SwiftUI

struct SettingsDebugSection: View {
    @Environment(\.iconStyle) private var iconStyle: IconStyle

    let onOpen: (SettingsDestinations) -> Void

    var body: some View {
        Section {
            Row("Debug") {
                onOpen(.debugMenu)
            } leading: {
                SettingsIcon.debug.image(iconStyle).icon()
            }
            .navigatable()

            Row("Information") {
                onOpen(.debugInfo)
            } leading: {
                SettingsIcon.debugInfo.image(iconStyle).icon()
            }
            .navigatable()
        }
    }
}

#Preview {
    SettingsDebugSection { _ in }
}
#endif
