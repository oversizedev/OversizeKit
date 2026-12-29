//
// Copyright © 2026 Alexander Romanov
// SaleNotificationPlan.swift, created on 30.12.2026
//

import Foundation

struct SaleNotificationPlan: Equatable {
    let offerId: Int
    let title: String
    let body: String
    let date: Date

    var id: UUID? {
        UUID(uuidString: Self.identifierPrefix + String(format: "%012llX", Int64(offerId)))
    }
}

extension SaleNotificationPlan {
    static let identifierPrefix = "5A1E0FFE-0000-4000-8000-"
    static let offerIdKey = "saleOfferId"

    static func offerId(from userInfo: [AnyHashable: Any]?) -> Int? {
        (userInfo?[offerIdKey] as? String).flatMap(Int.init)
    }
}
