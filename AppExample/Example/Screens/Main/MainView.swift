//
// Copyright © 2023 Alexander Romanov
// MainView.swift, created on 25.09.2023
//

import OversizeKit
import OversizeNoticeKit
import OversizeUI
import SwiftUI

struct MainView: View {
    var body: some View {
        Layout(RootTab.main.title) {
            Section {
                NoticeListView()

                AdView()
            }
            .sectionBackgroundStyle(.plain)

            Section("Launcher") {
                Row("Onboarding, lockscreen, paywall and rate prompts are presented by Launcher before this screen becomes reachable")
                    .multilineTextAlignment(.leading)
            }
        }
        .listLayoutStyle(.insetGrouped)
        .accessibilityIdentifier(AccessibilityIdentifier.screen)
    }
}

extension MainView {
    enum AccessibilityIdentifier {
        static let screen = "main.screen"
    }
}

#Preview {
    NavigationStack {
        MainView()
    }
    .appEnvironment()
}
