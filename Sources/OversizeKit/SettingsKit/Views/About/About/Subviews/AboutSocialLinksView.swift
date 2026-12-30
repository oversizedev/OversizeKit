//
// Copyright © 2026 Alexander Romanov
// AboutSocialLinksView.swift, created on 30.12.2026
//

import OversizeResources
import OversizeServices
import OversizeUI
import SwiftUI

struct AboutSocialLinksView: View {
    var body: some View {
        HStack(spacing: .small) {
            link(Info.Company.facebookUrl, image: Image.Brands.Facebook.Circle.fill)
            link(Info.Company.instagramUrl, image: Image.Brands.Instagram.fill)
            link(Info.Company.twitterUrl, image: Image.Brands.xCom)
            link(Info.Company.telegramUrl, image: Image.Brands.Telegram.fill)
            link(Info.Company.dribbbleUrl, image: Image.Brands.Dribbble.fill)
        }
        .buttonStyle(.scale)
        .frame(maxWidth: 300)
        .controlMargin(.xSmall)
        .paddingContent(.horizontal)
    }

    @ViewBuilder
    private func link(_ url: URL?, image: Image) -> some View {
        if let url {
            Link(destination: url) {
                image
                    .renderingMode(.template)
                    .foregroundColor(Color.onSurfaceSecondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

#Preview {
    AboutSocialLinksView()
}
