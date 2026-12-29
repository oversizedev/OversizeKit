//
// Copyright © 2026 Alexander Romanov
// WebKitDemoView.swift, created on 19.09.2026
//

import OversizeKit
import OversizeUI
import SwiftUI

struct WebKitDemoView: View {
    @State private var url: URL? = URL(string: "https://oversize.app")
    @State private var previewSize: CGSize = .zero

    var body: some View {
        Layout("Web") {
            Section("Field") {
                URLPreviewField("Link", url: $url)
                    .padding(.medium)
            }

            if let url {
                Section("Row preview") {
                    URLFieldPreview(url: url)
                        .padding(.medium)
                }

                #if os(iOS)
                Section("Link preview") {
                    URLPreview(url: url, size: $previewSize)
                        .frame(height: previewSize.height)
                        .padding(.medium)
                }
                #endif
            }
        }
        .listLayoutStyle(.insetGrouped)
    }
}

#Preview {
    NavigationStack {
        WebKitDemoView()
    }
    .appEnvironment()
}
