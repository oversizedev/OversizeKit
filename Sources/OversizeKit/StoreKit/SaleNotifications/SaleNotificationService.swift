//
// Copyright © 2026 Alexander Romanov
// SaleNotificationService.swift, created on 30.12.2026
//

#if !os(tvOS)
import FactoryKit
import Foundation
import OversizeNotificationService

public actor SaleNotificationService {
    @LazyInjected(\.localNotificationService) private var localNotificationService: LocalNotificationServiceProtocol

    private let source: any SaleNotificationSource
    private let storage: AnnouncedSaleOfferStorage
    private let calendar: Calendar
    private let now: @Sendable () -> Date
    private var syncTask: Task<Void, Never>?
    private var lastChangeId = 0

    init(
        source: any SaleNotificationSource = StoreSaleNotificationSource(),
        storage: AnnouncedSaleOfferStorage = .init(),
        calendar: Calendar = .autoupdatingCurrent,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.source = source
        self.storage = storage
        self.calendar = calendar
        self.now = now
    }

    public var isEnabled: Bool {
        storage.defaults.bool(forKey: SaleNotificationSettings.isEnabledKey)
    }

    public func setEnabled(_ isEnabled: Bool) async -> Result<Void, Error> {
        lastChangeId += 1
        let changeId = lastChangeId
        var result: Result<Void, Error> = .success(())
        if isEnabled, case let .failure(error) = await localNotificationService.requestAccess() {
            result = .failure(error)
        }
        guard changeId == lastChangeId else { return .success(()) }
        storage.defaults.set(isEnabled && result.isSuccess, forKey: SaleNotificationSettings.isEnabledKey)
        await sync()
        return result
    }

    public func sync() async {
        if await !source.isAllowed() {
            await replaceScheduled(with: nil)
        }
        let previousTask = syncTask
        let task = Task {
            await previousTask?.value
            await performSync()
        }
        syncTask = task
        await task.value
    }

    private func performSync() async {
        guard await source.isAllowed() else {
            await replaceScheduled(with: nil)
            return
        }
        guard let content = await source.fetchContent() else { return }
        let isStillAllowed = await source.isAllowed()
        await replaceScheduled(with: isStillAllowed ? content.plan(now: now(), calendar: calendar) : nil)
    }

    private func replaceScheduled(with plan: SaleNotificationPlan?) async {
        let planId = plan?.id
        let pendingIds = await localNotificationService.fetchPendingIds()
        for pendingId in pendingIds
            where pendingId.hasPrefix(SaleNotificationPlan.identifierPrefix) && pendingId != planId?.uuidString
        {
            localNotificationService.removeRequest(withIdentifier: pendingId)
        }

        storage.replaceScheduled(offerId: plan?.offerId, date: plan?.date, now: now())
        guard let plan, let planId else { return }
        await localNotificationService.schedule(localNotification: .init(
            id: planId,
            categoryIdentifier: "sale",
            title: plan.title,
            body: plan.body,
            dateComponents: calendar.dateComponents(
                [.timeZone, .year, .month, .day, .hour, .minute],
                from: plan.date
            ),
            repeats: false,
            userInfo: [SaleNotificationPlan.offerIdKey: String(plan.offerId)]
        ))
    }
}

public extension Container {
    var saleNotificationService: Factory<SaleNotificationService> {
        self { SaleNotificationService() }.cached
    }
}
#endif
