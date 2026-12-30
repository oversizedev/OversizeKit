//
// Copyright © 2026 Alexander Romanov
// AppearanceSettingAppIconView.swift, created on 30.12.2026
//

#if os(iOS)
import OversizeUI
import SwiftUI

struct AppearanceSettingAppIconView: View {
    let iconNames: [String]
    let selectedIconName: String
    let onSelect: (String) -> Void

    private let columns = [
        GridItem(.adaptive(minimum: 78)),
    ]

    var body: some View {
        Section("App icon") {
            LazyVGrid(columns: columns, spacing: 24) {
                ForEach(iconNames, id: \.self) { iconName in
                    icon(iconName, isSelected: iconName == selectedIconName)
                        .onTapGesture {
                            onSelect(iconName)
                        }
                        .padding(3)
                }
            }
            .padding()
        }
    }

    private func icon(_ iconName: String, isSelected: Bool) -> some View {
        Image(iconName)
            .renderingMode(.original)
            .resizable()
            .scaledToFit()
            .frame(width: 78, height: 78)
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? Color.accent : Color.clear, lineWidth: isSelected ? 3 : 0)
            }
            .overlay(alignment: .bottomTrailing) {
                if isSelected {
                    Icon(Image.Base.check)
                        .iconSize(.small)
                        .iconColor(.white)
                        .padding(4)
                        .background {
                            Circle().fillAccent()
                        }
                        .offset(x: 7, y: 7)
                }
            }
    }
}

#Preview {
    AppearanceSettingAppIconView(iconNames: ["AppIcon", "AppIconDark"], selectedIconName: "AppIcon") { _ in }
}
#endif
