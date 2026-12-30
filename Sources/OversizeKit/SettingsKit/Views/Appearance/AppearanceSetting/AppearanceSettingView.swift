//
// Copyright © 2026 Alexander Romanov
// AppearanceSettingView.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeLocalizable
import OversizeNavigation
import OversizeUI
import SwiftUI

@View(module: AppearanceSetting.self)
public struct AppearanceSettingView: ViewProtocol {
    @Environment(\.theme) private var theme: ThemeSettings
    @Environment(\.isPremium) private var isPremium: Bool

    public var body: some View {
        NavigationLayout(L10n.Settings.apperance) {
            AppearanceSettingThemeView()

            #if os(iOS)
            Section("Accent color") {
                ColorSelector(selection: theme.$accentColor)
            }
            #endif

            AppearanceSettingAdvancedView(onAction: handle)

            #if os(iOS)
            if !viewState.alternateIconNames.isEmpty {
                AppearanceSettingAppIconView(
                    iconNames: viewState.alternateIconNames,
                    selectedIconName: viewState.selectedIconName
                ) {
                    reducer(.onTapAppIcon(name: $0, isPremium: isPremium))
                }
            }
            #endif
        }
        .listLayoutStyle(.insetGrouped)
        .preferredColorScheme(theme.appearance.colorScheme)
        #if os(iOS)
        .accentColor(theme.accentColor)
        #endif
        .task { reducer(.onAppear) }
        .navigationOpen($viewState.destination)
    }

    private func handle(_ action: AppearanceSettingAdvancedView.Action) {
        switch action {
        case .openFonts:
            reducer(.onTapFonts)
        case .openBorders:
            reducer(.onTapBorders)
        case .openRadius:
            reducer(.onTapRadius)
        }
    }
}

#Preview {
    AppearanceSetting.build()
}
