//
// Copyright © 2026 Alexander Romanov
// BorderSettingView.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeNavigation
import OversizeUI
import SwiftUI

@View(module: BorderSetting.self)
public struct BorderSettingView: ViewProtocol {
    @Environment(\.theme) private var theme: ThemeSettings

    public var body: some View {
        NavigationLayout("Borders in app") {
            Section {
                Toggle("Borders in app", isOn: theme.$borderApp)
                    .onChange(of: theme.borderApp) { _, isEnabled in
                        theme.setAllBorders(isEnabled: isEnabled)
                    }
                    .headline()
                    .foregroundColor(.onSurfacePrimary)
                    .padding(.horizontal, .medium)
                    .padding(.vertical, .small)

                if theme.borderApp {
                    BorderSettingOptionsView()
                }
            }
        }
        .listLayoutStyle(.insetGrouped)
    }
}

#Preview {
    BorderSetting.build()
}
