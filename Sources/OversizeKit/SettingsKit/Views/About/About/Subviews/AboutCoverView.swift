//
// Copyright © 2026 Alexander Romanov
// AboutCoverView.swift, created on 30.12.2026
//

import OversizeUI
import SwiftUI

struct AboutCoverView: View {
    @Environment(\.displayScale) private var displayScale

    let scale: CGFloat
    let placeholderHeight: CGFloat?

    var body: some View {
        ZStack(alignment: .top) {
            layer("about-layer3") {
                hiddenPlaceholder
            }

            layer("about-layer2") {
                Rectangle()
                    .fillSurfaceTertiary()
                    .rotationEffect(.degrees(45))
                    .padding(200)
                    .frame(height: placeholderHeight)
                    .overlay {
                        ProgressView()
                    }
            }

            layer("about-layer1") {
                hiddenPlaceholder
            }
        }
        .scaleEffect(scale)
        .frame(maxWidth: .infinity)
    }

    private var hiddenPlaceholder: some View {
        Color.clear
            .frame(height: placeholderHeight)
    }

    private func layer(_ name: String, @ViewBuilder placeholder: @escaping () -> some View) -> some View {
        CachedAsyncImage(
            url: URL(string: "https://cdn.oversize.design/assets/illustrations/scenes/\(name).png"),
            urlCache: .imageCache,
            scale: displayScale
        ) { image in
            image
                .resizable()
                .scaledToFit()
        } placeholder: {
            placeholder()
        }
    }
}

#Preview {
    AboutCoverView(scale: 1, placeholderHeight: 300)
}
