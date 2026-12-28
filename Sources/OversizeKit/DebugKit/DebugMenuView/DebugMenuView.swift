//
// Copyright © 2023 Alexander Romanov
// DebugMenuView.swift
//

import OversizeCore
import OversizeLocalizable
import OversizeNavigation
import OversizeNetwork
import OversizeServices
import OversizeUI
import SwiftUI

public struct DebugMenuView: View {
    @StateObject private var viewModel = DebugMenuViewModel()

    public init() {}

    public var body: some View {
        NavigationLayout("Debug") {
            contentView
        }
        .listLayoutStyle(.insetGrouped)
        .toolbarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    var contentView: some View {
        Section("API Server") {
            Picker("Server", selection: $viewModel.selectedServer) {
                ForEach(APIServer.allCases) { server in
                    Text(server.title).tag(server)
                }
            }
            #if !os(watchOS)
            .pickerStyle(.segmented)
            #endif
            .padding(.horizontal, .medium)
            .padding(.vertical, .small)
            .onChange(of: viewModel.selectedServer) { _, new in
                viewModel.onChangeAPIServer(new)
            }
        }

        Section {
            Row(
                "Rest onboarding",
                action: viewModel.onTapRestOnboarding
            )

            Row(
                "Rest app run count",
                action: viewModel.onTapRestAppRunCount
            )
        }
    }
}

#Preview {
    DebugMenuView()
}
