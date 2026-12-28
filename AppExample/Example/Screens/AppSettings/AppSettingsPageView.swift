//
// Copyright © 2023 Alexander Romanov
// AppSettingsPageView.swift, created on 25.09.2023
//

import OversizeKit
import OversizeUI
import SwiftUI

struct AppSettingsPageView: View {
    @AppStorage("AppState.Option") private var option: String = "Default option"

    var body: some View {
        Layout("Option") {
            Section {
                Row(option) {
                    Image(systemName: "checkmark.circle")
                }
            }
        }
        .listLayoutStyle(.insetGrouped)
        .accessibilityIdentifier(AccessibilityIdentifier.screen)
    }
}

extension AppSettingsPageView {
    enum AccessibilityIdentifier {
        static let screen = "settings.appSettingsPage.screen"
    }
}

#Preview {
    NavigationStack {
        AppSettingsPageView()
    }
    .appEnvironment()
}
