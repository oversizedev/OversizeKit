//
// Copyright © 2023 Alexander Romanov
// SettingsView.swift
//

import NavigatorUI
import OversizeLocalizable
import OversizeNavigation
import OversizeServices
import OversizeStoreService
import OversizeUI
import SwiftUI

public struct SettingsView<AppSection: View, HeadSection: View>: View {
    @State private var destination: SettingsDestinations?

    private let appSection: AppSection
    private let headSection: HeadSection

    public init(
        @ViewBuilder appSection: () -> AppSection,
        @ViewBuilder headSection: () -> HeadSection
    ) {
        self.appSection = appSection()
        self.headSection = headSection()
    }

    public var body: some View {
        NavigationLayout(L10n.Settings.title) {
            if FeatureFlags.app.storeKit == true, StoreConfiguration.isStoreAvailable {
                Section {
                    PremiumBannerRow()
                }
                .sectionRowsPadding(.hidden)
            }

            #if os(iOS)
            SettingsGeneralSection(appSection: appSection, onOpen: open)
            #else
            appSection
            #endif

            #if DEBUG
            SettingsDebugSection(onOpen: open)
            #endif

            #if os(iOS)
            SettingsSupportSection(onOpen: open)
            SettingsAboutSection(onOpen: open)
            #else
            Section("Feedback") {
                FeedbackRowsView(mailContact: .current(subject: "Feedback")) { mail in
                    open(mail.destination)
                }
            }
            #endif
        }
        .listLayoutStyle(.insetGrouped)
        .toolbarTitleDisplayMode(.inline)
        .navigationOpen($destination)
    }

    private func open(_ destination: SettingsDestinations) {
        self.destination = destination
    }
}

public extension SettingsView where HeadSection == EmptyView {
    init(@ViewBuilder appSection: () -> AppSection) {
        self.init(appSection: appSection, headSection: { EmptyView() })
    }
}

#Preview {
    ManagedNavigationStack {
        SettingsView {
            Row("App settings") {} leading: {
                Icon(Image.Base.setting)
            }
            .navigatable()
            .buttonStyle(.row)
        }
        .navigationDestinationAutoReceive(SettingsDestinations.self)
    }
    .appEnvironment()
}
