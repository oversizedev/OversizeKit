//
// Copyright © 2026 Alexander Romanov
// CloudSyncStatus.swift, created on 30.12.2026
//

import CoreData

enum CloudSyncStatus: Equatable {
    case idle
    case syncing(String)
    case success
    case failed(String)

    init?(notification: Notification) {
        guard let event = notification.userInfo?[NSPersistentCloudKitContainer.eventNotificationUserInfoKey]
            as? NSPersistentCloudKitContainer.Event
        else { return nil }

        if event.endDate == nil {
            self = .syncing(Self.label(for: event.type))
        } else if let error = event.error {
            self = .failed(error.localizedDescription)
        } else {
            self = event.succeeded ? .success : .idle
        }
    }

    private static func label(for type: NSPersistentCloudKitContainer.EventType) -> String {
        switch type {
        case .setup: "Setting up iCloud sync"
        case .import: "Downloading from iCloud"
        case .export: "Uploading to iCloud"
        @unknown default: "Syncing"
        }
    }
}
