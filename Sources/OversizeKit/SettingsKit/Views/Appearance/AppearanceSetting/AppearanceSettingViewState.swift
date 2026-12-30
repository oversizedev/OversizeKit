//
// Copyright © 2026 Alexander Romanov
// AppearanceSettingViewState.swift, created on 30.12.2026
//

import Observation
import OversizeArchitecture

@Observable
public final class AppearanceSettingViewState: ViewStateProtocol {
    var alternateIconNames: [String] = []
    var selectedIconName: String = "AppIcon"
    var destination: SettingsDestinations?

    public init(input _: AppearanceSetting.Input?) {}
}
