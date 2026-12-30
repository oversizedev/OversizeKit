//
// Copyright © 2026 Alexander Romanov
// AboutView.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeLocalizable
import OversizeNavigation
import OversizeServices
import OversizeUI
import SwiftUI

@View(module: About.self)
public struct AboutView: ViewProtocol {
    @State private var screenWidth: CGFloat = 0

    public var body: some View {
        NavigationCoverLayout(L10n.Settings.about, coverHeight: coverHeight) {
            content
        } cover: {
            AboutCoverView(
                scale: coverScale,
                placeholderHeight: screenWidth > 0 ? imageHeight : nil
            )
            .frame(height: imageHeight)
            .frame(maxHeight: .infinity, alignment: .top)
        } contentBackground: {
            Color.backgroundSecondary
        } background: {
            Color.backgroundSecondary
        }
        .listLayoutStyle(.insetGrouped)
        .readSize { screenWidth = $0.width }
        #if os(iOS)
        .task { reducer(.onAppear) }
        .sheet(isPresented: $viewState.isSharePresented) {
            if let shareUrl = Info.App.appStoreUrl {
                ActivityViewController(activityItems: [shareUrl])
                    .presentationDetents([.medium, .large])
            }
        }
        #endif
        .navigationOpen($viewState.destination)
    }

    @ViewBuilder
    private var content: some View {
        Section {
            AboutHeaderView(isLargeScreen: isLargeScreen)
        }
        .sectionBackgroundStyle(.plain)

        AboutActionsView(isMailAvailable: viewState.mail != nil, onAction: handle)

        AboutAppsView(
            apps: viewState.apps,
            presentedAppId: $viewState.presentedAppId
        ) {
            reducer(.onTapApp(id: $0))
        }

        AboutLinksView(onAction: handle)

        Section {
            AboutFooterView()
        }
        .sectionBackgroundStyle(.plain)
    }

    private var isLargeScreen: Bool {
        screenWidth >= 500
    }

    private var imageHeight: CGFloat {
        screenWidth > 0 ? min(screenWidth / 1.16, 420) : 300
    }

    private var coverScale: CGFloat {
        isLargeScreen ? 0.9 : 1.4
    }

    private var coverHeight: CGFloat {
        imageHeight * max(1, (1 + coverScale) / 2)
    }

    private func handle(_ action: AboutActionsView.Action) {
        switch action {
        case .suggestIdea:
            reducer(.onTapSuggestIdea)
        case .share:
            reducer(.onTapShare)
        }
    }

    private func handle(_ action: AboutLinksView.Action) {
        switch action {
        case .openResources:
            reducer(.onTapOurResources)
        case let .openLink(url):
            reducer(.onTapLink(url))
        }
    }
}

#Preview {
    About.build()
}
