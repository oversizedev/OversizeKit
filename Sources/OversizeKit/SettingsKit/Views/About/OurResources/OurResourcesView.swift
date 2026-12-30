//
// Copyright © 2026 Alexander Romanov
// OurResourcesView.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeNavigation
import OversizeResources
import OversizeUI
import SwiftUI

@View(module: OurResources.self)
public struct OurResourcesView: ViewProtocol {
    public var body: some View {
        NavigationLayout("Our open resources") {
            Section {
                if let gitHubUrl = viewState.gitHubUrl {
                    Link(destination: gitHubUrl) {
                        Row("GitHub Open Source") {
                            Image.Brands.github.icon()
                        }
                    }
                    .buttonStyle(.row)
                }

                if let figmaUrl = viewState.figmaUrl {
                    Link(destination: figmaUrl) {
                        Row("Figma Community") {
                            Image.Brands.figma.icon()
                        }
                    }
                    .buttonStyle(.row)
                }
            }
        }
        .listLayoutStyle(.insetGrouped)
    }
}

#Preview {
    OurResources.build()
}
