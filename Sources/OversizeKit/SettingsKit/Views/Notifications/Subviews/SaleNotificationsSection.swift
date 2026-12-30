//
// Copyright © 2026 Alexander Romanov
// SaleNotificationsSection.swift, created on 30.12.2026
//

#if !os(tvOS)
import OversizeUI
import SwiftUI

struct SaleNotificationsSection: View {
    let isEnabled: Bool
    let onChange: (Bool) -> Void

    var body: some View {
        Section {
            Switch(isOn: Binding(get: { isEnabled }, set: { onChange($0) })) {
                Row(
                    "Offers and discounts",
                    subtitle: "Get a notification on the first day of a sale. You can turn it off at any time."
                )
            }
        }
    }
}

#Preview {
    SaleNotificationsSection(isEnabled: true) { _ in }
}
#endif
