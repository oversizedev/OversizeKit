//
// Copyright © 2026 Alexander Romanov
// OurResourcesViewState.swift, created on 30.12.2026
//

import Foundation
import Observation
import OversizeArchitecture

@Observable
public final class OurResourcesViewState: ViewStateProtocol {
    let gitHubUrl = URL(string: "https://github.com/oversizedev")
    let figmaUrl = URL(string: "https://www.figma.com/@oversizedesign")

    public init(input _: OurResources.Input?) {}
}
