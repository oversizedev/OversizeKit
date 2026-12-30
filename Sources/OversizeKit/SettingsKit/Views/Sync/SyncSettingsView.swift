//
// Copyright © 2026 Alexander Romanov
// SyncSettingsView.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeLocalizable
import OversizeNavigation
import OversizeUI
import SwiftUI

@View(module: SyncSettings.self)
public struct SyncSettingsView: ViewProtocol {
    public var body: some View {
        NavigationListLayout(L10n.Title.synchronization) {
            if viewState.isCloudKitAvailable {
                ListSection {
                    Toggle(isOn: Binding(
                        get: { viewState.cloudKitEnabled },
                        set: { reducer(.onChangeCloudKit(isEnabled: $0)) }
                    )) {
                        ListRow(
                            L10n.Settings.iCloudSync,
                            subtitle: viewState.syncStatusTitle,
                            leading: {
                                syncStatusIcon.iconOnSurface()
                            }
                        )
                        .premium()
                    }
                    .onPremiumTap()

                } footer: {
                    if viewState.isShowRestartWarning {
                        Text("Changes will take effect after restarting the app")
                    }
                }
            }

            if viewState.isHealthKitAvailable {
                ListSection {
                    Toggle(isOn: Binding(
                        get: { viewState.healthKitEnabled },
                        set: { reducer(.onChangeHealthKit(isEnabled: $0)) }
                    )) {
                        ListRow(
                            "HealthKit synchronization",
                            subtitle: "After switching on, data from the Health app will be downloaded",
                            leading: {
                                Icon(Image.Romantic.heart)
                                    .iconOnSurface()
                            }
                        )
                    }
                }
            }
        }
        .listLayoutStyle(.insetGrouped)
        .task { reducer(.onAppear) }
        .onDisappear { reducer(.onDisappear) }
    }

    @ViewBuilder
    private var syncStatusIcon: some View {
        switch viewState.syncStatus {
        case .idle:
            Icon(Image.Weather.cloud2)
                .iconColor(Color.onSurfaceTertiary)
        case .syncing:
            Icon(Image.Arrow.update)
                .iconColor(Color.onSurfacePrimary)
        case .success:
            Icon(Image.Weather.cloud2)
                .iconColor(Color.onSurfacePrimary)
        case .failed:
            Icon(Image.Base.Exclamationmark.triangle)
                .iconColor(Color.warning)
        }
    }
}

#Preview {
    SyncSettings.build()
}
