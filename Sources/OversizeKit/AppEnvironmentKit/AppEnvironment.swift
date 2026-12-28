//
// Copyright © 2023 Alexander Romanov
// AppEnvironment.swift
//

import FactoryKit
import OversizeServices
import OversizeStoreService
import OversizeUI
import SwiftUI

public struct AppEnvironmentModifier: ViewModifier {
    @Injected(\.appStateService) private var appState: AppStateService
    @Injected(\.settingsService) private var settingsService: SettingsServiceProtocol
    @Injected(\.appStoreReviewService) private var appStoreReviewService: AppStoreReviewService

    @Environment(\.scenePhase) private var scenePhase: ScenePhase
    @Environment(\.theme) private var theme: ThemeSettings
    @AppStorage("AppState.PremiumState") private var isPremium: Bool = false

    @State private var blurRadius: CGFloat = 0

    public init() {}

    public func body(content: Content) -> some View {
        content
            .blur(radius: blurRadius)
            .preferredColorScheme(theme.appearance.colorScheme)
            .premiumStatus(isPremium)
            .theme(ThemeSettings())
            #if os(iOS)
            .tint(theme.accentColor)
            #endif
            .onChange(of: scenePhase) { _, phase in
                onChangeScenePhase(phase)
            }
    }

    private func onChangeScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .active:
            if settingsService.blurMinimizeEnabled {
                withAnimation {
                    blurRadius = 0
                }
            }
        case .background:
            if settingsService.blurMinimizeEnabled {
                withAnimation {
                    blurRadius = 10
                }
            }
        case .inactive:
            if settingsService.blurMinimizeEnabled {
                withAnimation {
                    blurRadius = 10
                }
            }
        @unknown default:
            break
        }
    }
}

public extension View {
    func appEnvironment() -> some View {
        modifier(AppEnvironmentModifier())
    }
}
