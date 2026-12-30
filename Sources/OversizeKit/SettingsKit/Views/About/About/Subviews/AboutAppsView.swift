//
// Copyright © 2026 Alexander Romanov
// AboutAppsView.swift, created on 30.12.2026
//

import OversizeCore
import OversizeLocalizable
import OversizeNetwork
import OversizeServices
import OversizeUI
import SwiftUI

struct AboutAppsView: View {
    let apps: LoadingState<[Components.Schemas.App]>
    @Binding var presentedAppId: String?
    let onTapApp: (String) -> Void

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: .zero) {
                Text(L10n.About.otherApplications.uppercased())
                    .caption(true)
                    .foregroundColor(.onSurfaceSecondary)
                    .padding(.top, 12)
                    .padding(.leading, 26)
                    .padding(.bottom, 18)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: .small) {
                        appCards

                        if let appsUrl = Info.Developer.appsUrl {
                            allAppsCard(url: appsUrl)
                        }
                    }
                    .padding(.horizontal, .medium)
                }
                .padding(.bottom, 16)
            }
        }
    }

    @ViewBuilder
    private var appCards: some View {
        switch apps {
        case .idle, .loading:
            ForEach(0 ... 6, id: \.self) { _ in
                AboutAppCardView.placeholder
            }
        case let .result(apps):
            ForEach(apps) { app in
                Button {
                    onTapApp(app.id)
                } label: {
                    AboutAppCardView(name: app.name, iconUrl: app.iconUrl.flatMap { URL(string: $0) })
                }
                .buttonStyle(.scale)
                #if os(iOS)
                .appStoreOverlay(isPresent: isPresented(appId: app.id), appId: app.id)
                #endif
            }
        case .error:
            EmptyView()
        }
    }

    private func allAppsCard(url: URL) -> some View {
        VStack(spacing: .xSmall) {
            Link(destination: url) {
                ZStack {
                    AboutAppCardView.placeholder

                    Icon(Image.Base.link)
                }
            }

            Text("All apps")
                .caption(.medium)
                .multilineTextAlignment(.center)
                .foregroundColor(.onSurfaceSecondary)
                .frame(width: 74)
        }
    }

    private func isPresented(appId: String) -> Binding<Bool> {
        Binding(
            get: { presentedAppId == appId },
            set: { isPresented in
                if !isPresented, presentedAppId == appId {
                    presentedAppId = nil
                }
            }
        )
    }
}

#Preview {
    AboutAppsView(apps: .loading, presentedAppId: .constant(nil)) { _ in }
}
