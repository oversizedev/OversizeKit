//
// Copyright © 2026 Alexander Romanov
// AppearanceSettingViewModel.swift, created on 30.12.2026
//

import OversizeArchitecture
import OversizeCore
import OversizeServices
#if os(iOS)
import UIKit
#endif

@ViewModel(module: AppearanceSetting.self)
public actor AppearanceSettingViewModel: ViewModelProtocol {
    func onAppear() async {
        #if os(iOS)
        await state.update {
            $0.alternateIconNames = UIApplication.shared.supportsAlternateIcons ? Info.App.alternateIconNames : []
            $0.selectedIconName = Info.App.alternateIconName ?? "AppIcon"
        }
        #endif
    }

    func onTapAppIcon(name: String, isPremium: Bool) async {
        guard isPremium else {
            await state.update { $0.destination = .premium }
            return
        }
        #if os(iOS)
        await changeAppIcon(name: name)
        #endif
    }

    func onTapFonts() async {
        await state.update { $0.destination = .font }
    }

    func onTapBorders() async {
        await state.update { $0.destination = .border }
    }

    func onTapRadius() async {
        await state.update { $0.destination = .radius }
    }

    #if os(iOS)
    @MainActor
    private func changeAppIcon(name: String) async {
        let previousIconName = state.selectedIconName
        state.selectedIconName = name
        do {
            try await UIApplication.shared.setAlternateIconName(name)
            Log.info("App icon changed")
        } catch {
            state.selectedIconName = previousIconName
            Log.error("App icon change failed", error: error)
        }
    }
    #endif
}
