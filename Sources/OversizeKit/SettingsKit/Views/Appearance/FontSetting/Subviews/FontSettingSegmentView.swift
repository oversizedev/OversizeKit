//
// Copyright © 2026 Alexander Romanov
// FontSettingSegmentView.swift, created on 30.12.2026
//

import OversizeCore
import OversizeUI
import SwiftUI

struct FontSettingSegmentView: View {
    let title: String
    @Binding var selection: FontDesignType

    var body: some View {
        VStack(alignment: .leading, spacing: .small) {
            Text(title.uppercased())
                .bold()
                .caption()
                .onBackgroundSecondary()

            SegmentedPickerSelector(FontDesignType.allCases, selection: $selection) { fontStyle, _ in
                VStack(alignment: .center, spacing: 8) {
                    Text("Aa")
                        .font(.system(size: 28, weight: .heavy, design: fontStyle.system))
                        .foregroundColor(.onSurfacePrimary)

                    Text(fontStyle.rawValue.capitalizingFirstLetter())
                        .font(.system(size: 12, weight: .medium, design: fontStyle.system))
                        .foregroundColor(.onSurfacePrimary)
                }
            }
            .segmentedControlStyle(.island(selected: .graySurface))
        }
    }
}

#Preview {
    FontSettingSegmentView(title: "Button", selection: .constant(.default))
}
