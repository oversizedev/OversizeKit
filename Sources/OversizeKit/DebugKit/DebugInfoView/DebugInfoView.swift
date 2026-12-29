//
// Copyright © 2023 Alexander Romanov
// DebugInfoView.swift
//

import OversizeCore
import OversizeLocalizable
import OversizeNavigation
import OversizeServices
import OversizeUI
import SwiftUI

public struct DebugInfoView: View {
    @StateObject private var viewModel = DebugInfoViewModel()

    public init() {}

    public var body: some View {
        NavigationLayout("Information") {
            contentView
        }
        .listLayoutStyle(.insetGrouped)
        .toolbarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadReviewData()
        }
    }

    @ViewBuilder
    var contentView: some View {
        Section("App State") {
            Row(
                "App Run Count",
                subtitle: "\(viewModel.appStateService.appRunCount) runs"
            )
            Row(
                "First Run Date",
                subtitle: viewModel.appStateService.firstRunDate.formatted(date: .abbreviated, time: .standard)
            )
            Row("Last Run Date",
                subtitle: viewModel.appStateService.lastRunDate.formatted(date: .abbreviated, time: .standard))
            Row(
                "App last Run Version",
                subtitle: viewModel.appStateService.lastRunVersion
            )
        }
        .sectionBordered()
        .sectionRowsPadding(.visible)
        .rowContentMargins(.init(horizontal: .medium, vertical: .xxxSmall))

        Section("Review") {
            Row(
                "App launches for review",
                subtitle: "Current: \(viewModel.appStateService.appRunCount), next request after \(viewModel.nextLaunchReviewCount) launches"
            )
            Row(
                "Events to show review request count",
                subtitle: "Current: \(viewModel.eventCount), next request after \(viewModel.nextEventReviewCount) events",
                action: viewModel.onTapAddEvent
            )
            Row(
                "App Review banner closed date",
                subtitle: viewModel.reviewBannerClosedDate.formatted(date: .abbreviated, time: .standard)
            )
            Row(
                "App Review estimate date",
                subtitle: viewModel.reviewEstimateDate.formatted(date: .abbreviated, time: .standard)
            )
        }
        .sectionBordered()
        .sectionRowsPadding(.visible)
        .rowContentMargins(.init(horizontal: .medium, vertical: .xxxSmall))
    }
}

#Preview {
    DebugInfoView()
}
