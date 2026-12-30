//
// Copyright © 2026 Alexander Romanov
// SaleNotificationTests.swift, created on 30.12.2026
//

#if !os(tvOS)
import FactoryKit
import FactoryTesting
import Foundation
@testable import OversizeKit
import OversizeNetwork
import OversizeNotificationService
import Testing

@Suite("Sale notifications", .container)
struct SaleNotificationTests {
    private let notifications = NotificationsMock()
    private let source = SourceMock()
    private let storage = AnnouncedSaleOfferStorage(suiteName: "SaleNotificationTests.\(UUID().uuidString)")

    @Test("The notification fires at the first 10:00 local time after the start", arguments: [
        ("Europe/Moscow", "2027-02-14T07:00:00Z"),
        ("America/Los_Angeles", "2027-02-14T18:00:00Z"),
        ("Asia/Tokyo", "2027-02-14T01:00:00Z"),
        ("Pacific/Kiritimati", "2027-02-14T20:00:00Z"),
    ])
    func localFireDate(timeZone: String, expected: String) throws {
        let plan = try content([offer(1)]).plan(now: date("2027-01-10T00:00:00Z"), calendar: calendar(timeZone))
        #expect(try plan?.date == date(expected))
    }

    @Test("Past, short, closed and foreign offers are skipped")
    func ineligibleOffers() throws {
        let now = try date("2027-02-14T12:00:00Z")
        let calendar = try calendar("UTC")
        #expect(try content([offer(1)]).plan(now: now, calendar: calendar) == nil)

        let earlier = try date("2027-01-10T00:00:00Z")
        let short = try offer(2, end: "2027-02-14T09:00:00Z")
        #expect(content([short]).plan(now: earlier, calendar: calendar) == nil)

        var closed = try content([offer(3)])
        closed.closedOfferIds = [3]
        #expect(closed.plan(now: earlier, calendar: calendar) == nil)

        var regional = try offer(4)
        regional.region = ["US"]
        var foreign = content([regional])
        foreign.regionCode = "DE"
        #expect(foreign.plan(now: earlier, calendar: calendar) == nil)
        foreign.regionCode = "US"
        #expect(foreign.plan(now: earlier, calendar: calendar)?.offerId == 4)
    }

    @Test("Premium users and stores without offer products get no notification")
    func requiresOfferProducts() throws {
        let now = try date("2027-01-10T00:00:00Z")
        var premium = try content([offer(1)])
        premium.isPremium = true
        #expect(try premium.plan(now: now, calendar: calendar("UTC")) == nil)

        var withoutProducts = try content([offer(1)])
        withoutProducts.hasOfferProducts = false
        #expect(try withoutProducts.plan(now: now, calendar: calendar("UTC")) == nil)
    }

    @Test("Placeholders are filled or the text is rejected")
    func placeholders() {
        let texts = SaleOfferTexts(salePercent: "50", trialPeriod: "7 days")
        #expect(texts.resolved("<salePercent>% off, <freeDays> days free") == "50% off, 7 days free")
        #expect(texts.resolved("For <subscriptionName>") == nil)
        #expect(texts.resolved("<unknown> sale") == nil)
    }

    @Test("The headline replaces a description that cannot be filled")
    func headlineFallback() throws {
        var item = try offer(1)
        item.description = "For <subscriptionName>"
        item.headline = "Now <salePercent>% off"
        let plan = try content([item]).plan(now: date("2027-01-10T00:00:00Z"), calendar: calendar("UTC"))
        #expect(plan?.body == "Now 50% off")
    }

    @Test("A delivered offer stays announced, a cancelled one does not")
    func announcedOffer() throws {
        let first = try date("2027-02-14T10:00:00Z")
        let second = try date("2027-02-20T10:00:00Z")
        let between = try date("2027-02-15T00:00:00Z")

        try storage.replaceScheduled(offerId: 1, date: first, now: date("2027-02-01T00:00:00Z"))
        #expect(try storage.announcedOfferId(now: date("2027-02-02T00:00:00Z")) == nil)
        #expect(storage.announcedOfferId(now: between) == 1)

        storage.replaceScheduled(offerId: 2, date: second, now: between)
        #expect(storage.announcedOfferId(now: between) == 1)

        storage.replaceScheduled(offerId: nil, date: nil, now: between)
        #expect(storage.announcedOfferId(now: second) == 1)
    }

    @Test("Repeated sync keeps one identifier and carries the offer id")
    func repeatedSync() async throws {
        try await source.set(content: content([offer(7)]))
        let service = try makeService()
        await service.sync()
        await service.sync()

        let pending = notifications.pending
        #expect(pending.count == 1)
        #expect(SaleNotificationPlan.offerId(from: pending.values.first?.userInfo) == 7)
    }

    @Test("Moved dates replace the scheduled notification")
    func movedDates() async throws {
        let service = try makeService()
        try await source.set(content: content([offer(1)]))
        await service.sync()
        try await source.set(content: content([offer(1, start: "2027-02-15T00:00:00Z")]))
        await service.sync()

        #expect(notifications.pending.count == 1)
        #expect(notifications.pending.values.first?.dateComponents?.day == 15)
    }

    @Test("A cancelled offer is removed and other notifications stay")
    func cancelledOffer() async throws {
        let otherId = UUID()
        await notifications.schedule(localNotification: .init(id: otherId, title: "Trial", body: "Ends", timeInterval: 60))
        let service = try makeService()
        try await source.set(content: content([offer(1)]))
        await service.sync()
        #expect(notifications.pending.count == 2)

        await source.set(content: content([]))
        await service.sync()
        #expect(Array(notifications.pending.keys) == [otherId.uuidString])
    }

    @Test("An earlier offer takes the place of the scheduled one")
    func earlierOffer() async throws {
        let service = try makeService()
        try await source.set(content: content([offer(1)]))
        await service.sync()
        try await source.set(content: content([offer(1), offer(2, start: "2027-02-01T00:00:00Z")]))
        await service.sync()

        #expect(notifications.pending.count == 1)
        #expect(SaleNotificationPlan.offerId(from: notifications.pending.values.first?.userInfo) == 2)
    }

    @Test("A failed load keeps the schedule, withdrawn consent clears it")
    func failureAndWithdrawnConsent() async throws {
        let service = try makeService()
        try await source.set(content: content([offer(1)]))
        await service.sync()

        await source.set(content: nil)
        await service.sync()
        #expect(notifications.pending.count == 1)

        await source.set(isAllowed: false)
        await service.sync()
        #expect(notifications.pending.isEmpty)
    }

    @Test("Consent withdrawn while loading prevents scheduling")
    func consentWithdrawnWhileLoading() async throws {
        try await source.set(content: content([offer(1)]))
        await source.withdrawConsentOnFetch()
        try await makeService().sync()
        #expect(notifications.pending.isEmpty)
    }

    @Test("Denied notification access turns sale notifications off and shows the alert")
    @MainActor
    func deniedAccess() async throws {
        let service = try makeService(notifications: NotificationsMock(isAccessGranted: false))
        Container.shared.saleNotificationService.register { service }
        let state = NotificationsSettingsViewState(input: nil)
        let viewModel = NotificationsSettingsViewModel(state: state, input: nil, output: nil)

        await viewModel.handleAction(.onChangeSaleNotifications(isEnabled: true))
        #expect(state.saleNotificationsEnabled == false)
        #expect(state.isAccessDeniedAlertPresented)
        #expect(await service.isEnabled == false)
    }

    @Test("Turning sale notifications off wins over a pending access request")
    func disabledWhileRequestingAccess() async throws {
        let notifications = NotificationsMock {
            _ = await Container.shared.saleNotificationService().setEnabled(false)
        }
        let service = try makeService(notifications: notifications)
        Container.shared.saleNotificationService.register { service }

        _ = await service.setEnabled(true)
        #expect(await service.isEnabled == false)
    }
}

private extension SaleNotificationTests {
    func makeService(notifications: NotificationsMock? = nil) throws -> SaleNotificationService {
        let mock = notifications ?? self.notifications
        Container.shared.localNotificationService.register { mock }
        let now = try date("2027-01-10T00:00:00Z")
        return try SaleNotificationService(
            source: source,
            storage: storage,
            calendar: calendar("UTC"),
            now: { now }
        )
    }

    func date(_ string: String) throws -> Date {
        try Date(string, strategy: .iso8601)
    }

    func calendar(_ timeZone: String) throws -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: timeZone))
        return calendar
    }

    func offer(
        _ id: Int,
        start: String = "2027-02-14T00:00:00Z",
        end: String = "2027-02-20T23:59:59Z"
    ) throws -> Components.Schemas.InAppPurchaseOffer {
        try .init(id: id, title: "Sale", description: "<salePercent>% off", startDate: date(start), endDate: date(end))
    }

    func content(_ offers: [Components.Schemas.InAppPurchaseOffer]) -> SaleNotificationContent {
        .init(isPremium: false, hasOfferProducts: true, offers: offers, texts: .init(salePercent: "50"))
    }
}

private actor SourceMock: SaleNotificationSource {
    private var allowed = true
    private var content: SaleNotificationContent?
    private var withdrawsConsentOnFetch = false

    func set(content: SaleNotificationContent?) {
        self.content = content
    }

    func set(isAllowed: Bool) {
        allowed = isAllowed
    }

    func withdrawConsentOnFetch() {
        withdrawsConsentOnFetch = true
    }

    func isAllowed() -> Bool {
        allowed
    }

    func fetchContent() -> SaleNotificationContent? {
        if withdrawsConsentOnFetch {
            allowed = false
        }
        return content
    }
}
#endif
