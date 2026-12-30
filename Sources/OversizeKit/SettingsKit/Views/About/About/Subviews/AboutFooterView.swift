//
// Copyright © 2026 Alexander Romanov
// AboutFooterView.swift, created on 30.12.2026
//

import OversizeServices
import OversizeUI
import SwiftUI

struct AboutFooterView: View {
    var body: some View {
        VStack {
            if let websiteUrl = Info.Company.websiteUrl {
                Link(destination: websiteUrl) {
                    Text(title)
                        .footnote()
                        .foregroundColor(.onBackgroundTertiary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, .small)
        .padding(.bottom, 40)
    }

    private var title: String {
        guard let developerName = Info.Developer.name,
              let appVersion = Info.App.version?.description,
              let appName = Info.App.name,
              let appBuild = Info.App.build
        else { return "Developer" }
        return "© 2026 \(developerName). \(appName) \(appVersion) (\(appBuild))"
    }
}

#Preview {
    AboutFooterView()
}
