//
// Copyright © 2026 Alexander Romanov
// FontSettingViewState.swift, created on 30.12.2026
//

import Observation
import OversizeArchitecture

@Observable
public final class FontSettingViewState: ViewStateProtocol {
    var activeTab: FontSettingTab = .title

    public init(input _: FontSetting.Input?) {}
}
