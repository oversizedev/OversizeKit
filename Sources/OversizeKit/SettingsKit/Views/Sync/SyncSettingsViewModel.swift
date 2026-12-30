//
// Copyright © 2026 Alexander Romanov
// SyncSettingsViewModel.swift, created on 30.12.2026
//

import CoreData
import FactoryKit
import OversizeArchitecture
import OversizeServices

@ViewModel(module: SyncSettings.self)
public actor SyncSettingsViewModel: ViewModelProtocol {
    @Injected(\.settingsService) private var settingsService: SettingsServiceProtocol

    private var statusTask: Task<Void, Never>?

    func onAppear() async {
        observeSyncStatus()
        let cloudKitEnabled = await settingsService.cloudKitEnabled
        let healthKitEnabled = await settingsService.healthKitEnabled
        await state.update {
            $0.cloudKitEnabled = cloudKitEnabled
            $0.healthKitEnabled = healthKitEnabled
        }
    }

    func onDisappear() {
        statusTask?.cancel()
        statusTask = nil
    }

    func onChangeCloudKit(isEnabled: Bool) async {
        await state.update {
            $0.cloudKitEnabled = isEnabled
            $0.isShowRestartWarning = true
        }
        await settingsService.setCloudKitEnabled(isEnabled)
    }

    func onChangeHealthKit(isEnabled: Bool) async {
        await state.update { $0.healthKitEnabled = isEnabled }
        await settingsService.setHealthKitEnabled(isEnabled)
    }

    private func observeSyncStatus() {
        guard statusTask == nil else { return }
        statusTask = Task { [weak self] in
            let statuses = NotificationCenter.default
                .notifications(named: NSPersistentCloudKitContainer.eventChangedNotification)
                .compactMap { CloudSyncStatus(notification: $0) }
            for await status in statuses {
                await self?.updateSyncStatus(status)
            }
        }
    }

    private func updateSyncStatus(_ status: CloudSyncStatus) async {
        await state.update { $0.syncStatus = status }
    }
}
