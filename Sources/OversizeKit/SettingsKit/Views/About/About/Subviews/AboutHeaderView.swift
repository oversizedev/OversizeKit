//
// Copyright © 2026 Alexander Romanov
// AboutHeaderView.swift, created on 30.12.2026
//

import OversizeResources
import OversizeUI
import SwiftUI

struct AboutHeaderView: View {
    let isLargeScreen: Bool

    var body: some View {
        VStack(spacing: .zero) {
            logo

            Text("The Oversize project is made with love and attention to the design of the forces of only one person")
                .title3(.semibold)
                .foregroundColor(.onBackgroundPrimary)
                .padding(.horizontal, isLargeScreen ? 72 : 52)
                .padding(.bottom, .large)
                .multilineTextAlignment(.center)

            AboutSocialLinksView()
                .padding(.bottom, .small)
        }
    }

    @ViewBuilder
    private var logo: some View {
        if isLargeScreen {
            HStack(spacing: .xxSmall) {
                logoImage(size: 32)
                logoText
            }
            .padding(.bottom, .xSmall)
        } else {
            VStack(spacing: .xxSmall) {
                logoImage(size: 48)
                logoText
            }
            .padding(.vertical, .medium)
        }
    }

    private func logoImage(size: CGFloat) -> some View {
        Image.Brands.Oversize.fill
            .resizable()
            .renderingMode(.template)
            .foregroundColor(Color.onSurfacePrimary)
            .frame(width: size, height: size)
    }

    private var logoText: some View {
        Resource.overszieTextLogo
            .renderingMode(.template)
            .foregroundColor(Color.onSurfacePrimary)
    }
}

#Preview {
    AboutHeaderView(isLargeScreen: false)
}
