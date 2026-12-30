//
// Copyright © 2024 Alexander Romanov
// ResolveRouter.swift, created on 16.05.2024
//

import NavigatorUI
import OversizeNetwork
import SwiftUI

extension SettingsDestinations: NavigationDestination {
    public var body: some View {
        switch self {
        case .premium:
            StoreView()
        case .soundAndVibration:
            SoundsAndVibrationsSettings.build()
        case .appearance:
            AppearanceSetting.build()
        case .sync:
            SyncSettings.build()
        case let .premiumFeature(feature: feature):
            StoreFeatureDetailView(selection: feature)
        case .about:
            About.build()
        case .feedback:
            Feedback.build()
                .presentationDetents([.height(485)])
        case .ourResources:
            OurResources.build()
        case .support:
            Support.build()
                .presentationDetents([.height(460)])
        case .border:
            BorderSetting.build()
        case .font:
            FontSetting.build()
        case .radius:
            RadiusSetting.build()
        case .notifications:
            NotificationsSettings.build()
        case .setPINCode:
            SetPINCode.build(input: .init(action: .set))
        case .updatePINCode:
            SetPINCode.build(input: .init(action: .update))
        case .security:
            SecuritySettings.build()
        case let .offer(event: event):
            StoreSpecialOfferView(event: event)
        case let .webView(url: url):
            #if os(iOS) || os(macOS)
            WebPageView(url: url)
            #else
            EmptyView()
            #endif
        case let .sendMail(to: to, subject: subject, content: content):
            #if os(iOS)
            MailView(
                to: to,
                subject: subject,
                content: content
            )
            #else
            EmptyView()
            #endif
        case .debugMenu:
            DebugMenuView()
        case .debugInfo:
            DebugInfoView()
        case let .premiumInstructions(specialOfferMode):
            StoreInstructionsView(specialOfferMode: specialOfferMode)
        case .appUpdates:
            AppUpdates.buildCached()
        case let .appUpdate(version):
            AppUpdate.build(input: .init(version: version))
        }
    }

    public var method: NavigationMethod {
        switch self {
        case .webView, .sendMail, .updatePINCode, .setPINCode, .support, .feedback, .premium, .offer, .premiumFeature, .debugMenu, .debugInfo:
            .managedSheet
        default:
            .push
        }
    }
}
