//
// Copyright © 2026 Alexander Romanov
// StoreKitDemoView.swift, created on 19.09.2026
//

import OversizeKit
import OversizeUI
import SwiftUI

struct StoreKitDemoView: View {
    @State private var isShowStore = false
    @State private var isShowInstructions = false

    var body: some View {
        Layout("Store") {
            Section("Banner") {
                PremiumBannerRow()
            }
            .sectionRowsPadding(.hidden)

            Section("Screens") {
                Row("Paywall") {
                    isShowStore = true
                } leading: {
                    Image(systemName: "creditcard")
                }
                .navigatable()
                .buttonStyle(.row)

                Row("Trial instructions") {
                    isShowInstructions = true
                } leading: {
                    Image(systemName: "list.number")
                }
                .navigatable()
                .buttonStyle(.row)
            }

            Section("Premium content") {
                VStack(spacing: .zero) {
                    Row("Locked feature", subtitle: "Wrapped in premiumContent") {
                        Image(systemName: "lock")
                    }
                }
                .premiumContent("Premium feature", subtitle: "Subscribe to unlock this section")
            }

            Section("Premium tap") {
                Row("Opens the paywall on tap", subtitle: "Wrapped in onPremiumTap") {
                    Image(systemName: "hand.tap")
                }
                .onPremiumTap()
            }
        }
        .listLayoutStyle(.insetGrouped)
        .sheet(isPresented: $isShowStore) {
            StoreView()
        }
        .sheet(isPresented: $isShowInstructions) {
            StoreInstructionsView()
        }
    }
}

#Preview {
    NavigationStack {
        StoreKitDemoView()
    }
    .appEnvironment()
}
