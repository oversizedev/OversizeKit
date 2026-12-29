//
// Copyright © 2026 Alexander Romanov
// SaleNotificationSource.swift, created on 30.12.2026
//

#if !os(tvOS)
import FactoryKit
import Foundation
import OversizeNetwork
import OversizeServices
import OversizeStoreService
import UserNotifications

protocol SaleNotificationSource: Sendable {
    func isAllowed() async -> Bool
    func fetchContent() async -> SaleNotificationContent?
}

enum SaleNotificationSettings {
    static let isEnabledKey = "SettingsStore.saleNotificationsEnabled"
}

struct StoreSaleNotificationSource: SaleNotificationSource {
    func isAllowed() async -> Bool {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: SaleNotificationSettings.isEnabledKey),
              !defaults.bool(forKey: "AppState.PremiumState"),
              await StoreConfiguration.isStoreAvailable
        else { return false }

        let hasNotificationsSwitch = await FeatureFlags.app.notifications == true
        if hasNotificationsSwitch, !defaults.bool(forKey: SettingsService.Keys.notificationsEnabled) {
            return false
        }

        switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
        case .notDetermined, .denied:
            return false
        default:
            return true
        }
    }

    func fetchContent() async -> SaleNotificationContent? {
        let networkService = Container.shared.networkService()
        let storeKitService = Container.shared.storeKitService()

        guard case let .success(offers) = await networkService.fetchSpecialOffers(),
              case let .success(loadedProducts) = await Container.shared.storeProductsService().fetchProducts(),
              case let .success(products) = await storeKitService.updateCustomerProductStatus(products: loadedProducts)
        else { return nil }

        var texts = SaleOfferTexts()
        if let product = products.autoRenewable.first(where: \.isOffer) {
            let salePercent = storeKitService.salePercent(product: product, products: products)
            texts.salePercent = salePercent > 0 ? salePercent.toString : nil
            texts.trialPeriod = product.subscription?.introductoryOffer.map {
                storeKitService.daysLabel($0.period.value, unit: $0.period.unit)
            }
        }
        if let appStoreId = Info.App.appStoreId {
            guard case let .success(purchases) = await networkService.fetchInAppPurchases(appId: appStoreId) else {
                return nil
            }
            texts.subscriptionName = purchases.banner.badge
        }

        let defaults = UserDefaults.standard
        return SaleNotificationContent(
            isPremium: !products.purchasedAutoRenewable.isEmpty || !products.purchasedNonConsumable.isEmpty,
            hasOfferProducts: products.hasOffer,
            offers: offers,
            texts: texts,
            closedOfferIds: [
                defaults.integer(forKey: "AppState.LastClosedSpecialOfferSheet"),
                defaults.integer(forKey: "AppState.LastClosedSpecialOfferBanner"),
            ],
            regionCode: Locale.current.region?.identifier
        )
    }
}
#endif
