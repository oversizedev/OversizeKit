//
// Copyright © 2026 Alexander Romanov
// FeedbackView.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeNavigation
import OversizeResources
import OversizeUI
import SwiftUI

@View(module: Feedback.self)
public struct FeedbackView: ViewProtocol {
    public var body: some View {
        NavigationLayout("Feedback") {
            Section {
                FeedbackRowsView(mailContact: viewState.mailContact) {
                    reducer(.onTapMail($0))
                }
            }

            Section {
                Illustration.Characters.rate
                    .resizable()
                    .scaledToFit()
                    .frame(width: 156, height: 156)
                    .padding(.vertical, .medium)
            }
            .sectionBackgroundStyle(.plain)
        }
        .listLayoutStyle(.insetGrouped)
        .toolbarTitleDisplayMode(.inline)
        .navigationOpen($viewState.destination)
    }
}

#Preview {
    Feedback.build()
}
