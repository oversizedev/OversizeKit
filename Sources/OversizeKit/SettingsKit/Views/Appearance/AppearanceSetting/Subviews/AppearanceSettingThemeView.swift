//
// Copyright © 2026 Alexander Romanov
// AppearanceSettingThemeView.swift, created on 30.12.2026
//

import OversizeUI
import SwiftUI

struct AppearanceSettingThemeView: View {
    @Environment(\.theme) private var theme: ThemeSettings

    var body: some View {
        Section {
            HStack {
                ForEach(Appearance.allCases, id: \.self) { appearance in
                    HStack {
                        Spacer()

                        VStack(spacing: .zero) {
                            Text(appearance.name)
                                .foregroundColor(.onSurfacePrimary)
                                .font(.subheadline)
                                .bold()

                            appearance.image
                                .padding(.vertical, .medium)

                            selectionIcon(isSelected: appearance == theme.appearance)
                        }

                        Spacer()
                    }
                    .onTapGesture {
                        theme.appearance = appearance
                    }
                }
            }
            .padding(.vertical, .xSmall)
            .padding(.horizontal, .small)
        }
    }

    @ViewBuilder
    private func selectionIcon(isSelected: Bool) -> some View {
        if isSelected {
            Icon(Image.Base.Check.circle)
                .iconColor(Color.accent)
        } else {
            Circle()
                .strokeBorder(Color.onSurfaceSecondary, lineWidth: 1.5)
                .padding(2)
                .frame(width: 24, height: 24)
        }
    }
}

#Preview {
    AppearanceSettingThemeView()
}
