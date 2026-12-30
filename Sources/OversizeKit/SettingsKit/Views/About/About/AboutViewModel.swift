//
// Copyright © 2026 Alexander Romanov
// AboutViewModel.swift, created on 30.12.2026
//

import FactoryKit
import Foundation
import OversizeArchitecture
import OversizeNetwork

@ViewModel(module: About.self)
public actor AboutViewModel: ViewModelProtocol {
    @Injected(\.networkService) private var networkService: NetworkService

    func onAppear() async {
        guard await !state.apps.isResult else { return }
        await state.update { $0.apps = .loading }
        let result = await networkService.fetchApps(platforms: [platform])
        await state.update {
            switch result {
            case let .success(apps):
                $0.apps = .result(apps)
            case let .failure(error):
                $0.apps = .error(error)
            }
        }
    }

    func onTapApp(id: String) async {
        await state.update { $0.presentedAppId = id }
    }

    func onTapSuggestIdea() async {
        await state.update { $0.destination = $0.mail?.destination }
    }

    func onTapShare() async {
        await state.update { $0.isSharePresented = true }
    }

    func onTapOurResources() async {
        await state.update { $0.destination = .ourResources }
    }

    func onTapLink(_ url: URL) async {
        await state.update { $0.destination = .webView(url: url) }
    }

    private var platform: Components.Schemas.PlatformType {
        #if os(macOS) || targetEnvironment(macCatalyst)
        .macOS
        #elseif os(watchOS)
        .watchOS
        #elseif os(visionOS)
        .visionOS
        #elseif os(tvOS)
        .tvOS
        #else
        .iOS
        #endif
    }
}
