//
// Copyright © 2026 Alexander Romanov
// SaleNotificationContent.swift, created on 30.12.2026
//

import Foundation
import OversizeNetwork

struct SaleNotificationContent {
    var isPremium: Bool
    var hasOfferProducts: Bool
    var offers: [Components.Schemas.InAppPurchaseOffer]
    var texts: SaleOfferTexts
    var closedOfferIds: Set<Int> = []
    var regionCode: String?
}

extension SaleNotificationContent {
    private static let notificationHour = 10

    func plan(now: Date, calendar: Calendar) -> SaleNotificationPlan? {
        guard !isPremium, hasOfferProducts else { return nil }
        return offers
            .compactMap { plan(for: $0, now: now, calendar: calendar) }
            .min { ($0.date, $0.offerId) < ($1.date, $1.offerId) }
    }

    private func plan(
        for offer: Components.Schemas.InAppPurchaseOffer,
        now: Date,
        calendar: Calendar
    ) -> SaleNotificationPlan? {
        guard offer.startDate < offer.endDate,
              !closedOfferIds.contains(offer.id),
              isAvailableInRegion(offer),
              let date = notificationDate(startDate: offer.startDate, calendar: calendar),
              date > now,
              date < offer.endDate,
              let title = texts.resolved(offer.title),
              let body = [offer.description, offer.headline].compactMap({ $0 }).compactMap(texts.resolved).first
        else { return nil }
        return .init(offerId: offer.id, title: title, body: body, date: date)
    }

    private func isAvailableInRegion(_ offer: Components.Schemas.InAppPurchaseOffer) -> Bool {
        guard let regions = offer.region, !regions.isEmpty else { return true }
        return regionCode.map(regions.contains) ?? false
    }

    private func notificationDate(startDate: Date, calendar: Calendar) -> Date? {
        calendar.nextDate(
            after: startDate.addingTimeInterval(-1),
            matching: DateComponents(hour: Self.notificationHour, minute: 0, second: 0),
            matchingPolicy: .nextTime
        )
    }
}
