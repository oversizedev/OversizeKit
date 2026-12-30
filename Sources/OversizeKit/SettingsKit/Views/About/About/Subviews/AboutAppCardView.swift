//
// Copyright © 2026 Alexander Romanov
// AboutAppCardView.swift, created on 30.12.2026
//

import OversizeUI
import SwiftUI

struct AboutAppCardView: View {
    let name: String
    let iconUrl: URL?

    var body: some View {
        VStack(spacing: .xSmall) {
            CachedAsyncImage(url: iconUrl, urlCache: .imageCache) { image in
                image
                    .resizable()
                    .frame(width: 74, height: 74)
                    .mask(Self.shape)
                    .overlay {
                        Self.shape
                            .stroke(lineWidth: 1)
                            .opacity(0.15)
                    }
            } placeholder: {
                Self.placeholder
            }

            Text(name)
                .caption(.medium)
                .multilineTextAlignment(.center)
                .foregroundColor(.onSurfaceSecondary)
                .frame(width: 74)
        }
    }

    static var placeholder: some View {
        shape
            .fillSurfaceSecondary()
            .frame(width: 74, height: 74)
    }

    private static var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
    }
}

#Preview {
    AboutAppCardView(name: "Staybook", iconUrl: nil)
}
