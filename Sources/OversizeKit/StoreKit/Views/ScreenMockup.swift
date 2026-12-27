//
// Copyright © 2026 Alexander Romanov
// ScreenMockup.swift, created on 27.12.2026
//

import OversizeCore
import OversizeUI
import SwiftUI

struct ScreenMockup: View {
    let url: URL

    private let frameUrl = URL(string: "https://cdn.oversize.design/assets/mocks/iphone13/iPhone13.png")

    var body: some View {
        ZStack {
            CachedAsyncImage(url: url) { image in
                image
                    .resizable()
                    .scaledToFill()
                    .scaleEffect(0.89)
            } placeholder: {
                ZStack {
                    placeholder

                    ProgressView()
                }
            }

            CachedAsyncImage(url: frameUrl, urlCache: .imageCache) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                placeholder
            }
        }
    }

    private var placeholder: some View {
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .fill(Color.onPrimaryTertiary)
    }
}

#Preview {
    if let url = URL(string: "https://cdn.oversize.design/assets/apps/dressweather/screenshots/1.png") {
        ScreenMockup(url: url)
    }
}
