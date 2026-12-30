//
// Copyright © 2026 Alexander Romanov
// FontSettingGridView.swift, created on 30.12.2026
//

import OversizeCore
import OversizeUI
import SwiftUI

struct FontSettingGridView: View {
    @Binding var selection: FontDesignType

    var body: some View {
        GridSelect(FontDesignType.allCases, selection: $selection) { fontStyle, _ in
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Aa")
                        .font(.system(size: 34, weight: .heavy, design: fontStyle.system))
                        .foregroundColor(.onSurfacePrimary)

                    Text(fontStyle.rawValue.capitalizingFirstLetter())
                        .font(.system(size: 16, weight: .medium, design: fontStyle.system))
                        .foregroundColor(.onSurfacePrimary)
                }

                Spacer()
            }
            .padding()
        }
        .gridSelectStyle(.default(selected: .graySurface))
    }
}

#Preview {
    FontSettingGridView(selection: .constant(.default))
}
