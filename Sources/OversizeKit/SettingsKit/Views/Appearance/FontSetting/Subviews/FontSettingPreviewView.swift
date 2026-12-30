//
// Copyright © 2026 Alexander Romanov
// FontSettingPreviewView.swift, created on 30.12.2026
//

import OversizeUI
import SwiftUI

struct FontSettingPreviewView: View {
    private let sampleText = """
    Lorem ipsum dolor sit amet, consectetur adipiscing elit, \
    sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.
    """

    var body: some View {
        ScrollView {
            HStack {
                VStack(alignment: .leading, spacing: .medium) {
                    VStack(alignment: .leading, spacing: .xxSmall) {
                        Text("Overline".uppercased())
                            .bold()
                            .caption()
                            .onBackgroundSecondary()

                        Text("Large title")
                            .largeTitle()
                            .onBackgroundPrimary()

                        Text(sampleText)
                            .body()
                            .onBackgroundSecondary()
                    }

                    VStack(alignment: .leading, spacing: .xxSmall) {
                        Text("Title")
                            .title3()
                            .onBackgroundPrimary()

                        Text("Subtitle")
                            .headline()
                            .onBackgroundPrimary()

                        Text(sampleText)
                            .bold()
                            .subheadline()
                            .onBackgroundPrimary()

                        Text("Button")
                            .body()
                            .onBackgroundPrimary()
                            .padding(.top, .xxxSmall)
                    }
                }

                Spacer()
            }
            .padding(.vertical)
        }
    }
}

#Preview {
    FontSettingPreviewView()
}
