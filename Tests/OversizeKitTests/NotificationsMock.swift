//
// Copyright © 2026 Alexander Romanov
// NotificationsMock.swift, created on 30.12.2026
//

#if !os(tvOS)
import Foundation
import OversizeCore
import OversizeNotificationService
import Synchronization

final class NotificationsMock: LocalNotificationServiceProtocol {
    private let isAccessGranted: Bool
    private let onRequestAccess: @Sendable () async -> Void
    private let storage: Mutex<[String: LocalNotification]> = .init([:])

    var pending: [String: LocalNotification] {
        storage.withLock { $0 }
    }

    init(isAccessGranted: Bool = true, onRequestAccess: @escaping @Sendable () async -> Void = {}) {
        self.isAccessGranted = isAccessGranted
        self.onRequestAccess = onRequestAccess
    }

    func requestAuthorization() async throws {}

    func schedule(localNotification: LocalNotification) async {
        storage.withLock { $0[localNotification.id.uuidString] = localNotification }
    }

    func scheduleNotification(
        id _: UUID,
        title _: String,
        body _: String,
        timeInterval _: Double,
        repeatNotification _: Bool,
        scheduleType _: LocalNotification.ScheduleType,
        dateComponents _: DateComponents
    ) async {}

    func fetchPendingIds() async -> [String] {
        Array(pending.keys)
    }

    func removeRequest(withIdentifier identifier: String) {
        storage.withLock { $0[identifier] = nil }
    }

    func requestAccess() async -> Result<Bool, Error> {
        await onRequestAccess()
        return isAccessGranted ? .success(true) : .failure(NotificationError.accessDenied)
    }
}
#endif
