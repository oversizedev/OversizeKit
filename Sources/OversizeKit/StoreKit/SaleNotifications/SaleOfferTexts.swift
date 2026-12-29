//
// Copyright © 2026 Alexander Romanov
// SaleOfferTexts.swift, created on 30.12.2026
//

import Foundation

struct SaleOfferTexts: Equatable {
    var salePercent: String?
    var trialPeriod: String?
    var subscriptionName: String?

    func resolved(_ template: String) -> String? {
        var text = template
        let values = [
            ("<salePercent>", salePercent),
            ("<freeDays> days", trialPeriod),
            ("<freeDays>", trialPeriod),
            ("<subscriptionName>", subscriptionName),
        ]
        for (placeholder, value) in values {
            guard text.contains(placeholder) else { continue }
            guard let value, !value.isEmpty else { return nil }
            text = text.replacingOccurrences(of: placeholder, with: value)
        }
        let hasUnknownPlaceholder = text.range(of: "<[A-Za-z]+>", options: .regularExpression) != nil
        return text.isEmpty || hasUnknownPlaceholder ? nil : text
    }
}
