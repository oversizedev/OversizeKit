//
// Copyright © 2026 Alexander Romanov
// StoreProductsLoader.swift, created on 25.12.2026
//

import OversizeCore
import OversizeNetwork
import OversizeServices
import OversizeStoreService
import StoreKit

@MainActor
package struct StoreProductsLoader {
    private let storeKitService: StoreKitService
    private let networkService: NetworkService

    package init(storeKitService: StoreKitService, networkService: NetworkService) {
        self.storeKitService = storeKitService
        self.networkService = networkService
    }

    package func load() async -> Result<StoreKitProducts, Error> {
        guard StoreConfiguration.isStoreAvailable else {
            return .failure(StoreConfiguration.storeUnavailableError)
        }

        let productIdentifiers = await Self.productIdentifiers(
            configured: StoreConfiguration.productIdentifiers,
            appStoreId: Info.App.appStoreId,
            fetch: networkService.fetchAppStoreProductIds
        )

        switch productIdentifiers {
        case let .success(identifiers):
            let result = await storeKitService.requestProducts(productIds: identifiers)
            if case let .success(products) = result, products.autoRenewable.isEmpty, products.nonConsumable.isEmpty {
                return .failure(StoreConfiguration.noProductsError)
            }
            return result
        case let .failure(error):
            return .failure(error)
        }
    }

    static func productIdentifiers(
        configured: [String],
        appStoreId: String?,
        fetch: (String) async -> Result<[String], Error>
    ) async -> Result<[String], Error> {
        if !configured.isEmpty {
            return .success(configured)
        }
        guard let appStoreId else {
            return .failure(StoreConfiguration.storeUnavailableError)
        }
        let result = await fetch(appStoreId)
        if case let .success(identifiers) = result, identifiers.isEmpty {
            return .failure(StoreConfiguration.noProductsError)
        }
        return result
    }
}

package extension StoreKitProducts {
    var hasOffer: Bool {
        autoRenewable.contains(where: \.isOffer) || nonConsumable.contains(where: \.isOffer)
    }
}
