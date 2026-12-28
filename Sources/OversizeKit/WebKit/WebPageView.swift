//
// Copyright © 2026 Alexander Romanov
// WebPageView.swift, created on 27.12.2026
//

#if os(iOS) || os(macOS)
import OversizeUI
import SwiftUI

public struct WebPageView: View {
    @Environment(\.openURL) private var openURL

    private let url: URL

    public init(url: URL) {
        self.url = url
    }

    public var body: some View {
        WebPageRepresentable(url: url)
            .toolbarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Open in Browser", systemImage: "globe") {
                        openURL(url)
                    }
                    .labelStyle(.toolbar)
                    .buttonStyle(.toolbarSecondary)
                }
            }
            #if os(iOS)
            .toolbar(.hidden, for: .tabBar)
            #endif
    }
}

#Preview {
    if let url = URL(string: "https://www.apple.com") {
        NavigationStack {
            WebPageView(url: url)
        }
    }
}
#endif
