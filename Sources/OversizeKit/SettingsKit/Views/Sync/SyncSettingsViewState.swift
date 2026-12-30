//
// Copyright © 2026 Alexander Romanov
// SyncSettingsViewState.swift, created on 30.12.2026
//

import Observation
import OversizeArchitecture
import OversizeServices

@Observable
public final class SyncSettingsViewState: ViewStateProtocol {
    var cloudKitEnabled: Bool = false
    var healthKitEnabled: Bool = false
    var syncStatus: CloudSyncStatus = .idle
    var isShowRestartWarning: Bool = false

    var isCloudKitAvailable: Bool {
        FeatureFlags.app.сloudKit.valueOrFalse
    }

    var isHealthKitAvailable: Bool {
        FeatureFlags.app.healthKit.valueOrFalse
    }

    var syncStatusTitle: String? {
        guard cloudKitEnabled else { return nil }
        return switch syncStatus {
        case .idle: "iCloud is up to date"
        case let .syncing(message): message
        case .success: "Sync completed"
        case let .failed(message): "Sync failed: \(message)"
        }
    }

    public init(input _: SyncSettings.Input?) {}
}
