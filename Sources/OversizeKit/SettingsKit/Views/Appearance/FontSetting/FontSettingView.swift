//
// Copyright © 2026 Alexander Romanov
// FontSettingView.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeCore
import OversizeUI
import SwiftUI

@View(module: FontSetting.self)
public struct FontSettingView: ViewProtocol {
    @Environment(\.theme) private var theme: ThemeSettings

    public var body: some View {
        VStack(spacing: 0) {
            FontSettingPreviewView()

            SegmentedPickerSelector(FontSettingTab.allCases, selection: Binding(
                get: { viewState.activeTab },
                set: { reducer(.onChangeTab($0)) }
            )) { tab, _ in
                Text(tab.rawValue.capitalizingFirstLetter())
            } selectionView: {}
                .animation(.default, value: viewState.activeTab)

            selector
                .padding(.top, .small)
        }
        .padding(.horizontal)
        .padding(.bottom)
        .navigationTitle("Fonts")
    }

    @ViewBuilder
    private var selector: some View {
        switch viewState.activeTab {
        case .title:
            FontSettingGridView(selection: theme.$fontTitle)
        case .paragraph:
            FontSettingGridView(selection: theme.$fontParagraph)
        case .other:
            VStack(alignment: .leading, spacing: .medium) {
                FontSettingSegmentView(title: "Button", selection: theme.$fontButton)
                FontSettingSegmentView(title: "Overline & caption", selection: theme.$fontOverline)
            }
        }
    }
}

#Preview {
    FontSetting.build()
}
