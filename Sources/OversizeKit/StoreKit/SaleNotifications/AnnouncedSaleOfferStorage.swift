//
// Copyright © 2026 Alexander Romanov
// AnnouncedSaleOfferStorage.swift, created on 30.12.2026
//

import Foundation

struct AnnouncedSaleOfferStorage {
    private enum Key {
        static let announcedId = "SaleNotifications.announcedOfferId"
        static let scheduledId = "SaleNotifications.scheduledOfferId"
        static let scheduledDate = "SaleNotifications.scheduledDate"
    }

    var suiteName: String?

    private var defaults: UserDefaults {
        suiteName.flatMap(UserDefaults.init(suiteName:)) ?? .standard
    }

    func announcedOfferId(now: Date) -> Int? {
        if let date = defaults.object(forKey: Key.scheduledDate) as? Date, date <= now {
            return defaults.object(forKey: Key.scheduledId) as? Int
        }
        return defaults.object(forKey: Key.announcedId) as? Int
    }

    func replaceScheduled(offerId: Int?, date: Date?, now: Date) {
        if let announcedId = announcedOfferId(now: now) {
            defaults.set(announcedId, forKey: Key.announcedId)
        }
        defaults.set(offerId, forKey: Key.scheduledId)
        defaults.set(date, forKey: Key.scheduledDate)
    }
}
