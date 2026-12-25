//
// Copyright © 2026 Alexander Romanov
// ServiceRegistering.swift, created on 26.12.2026
//

import FactoryKit

package extension Container {
    var storeProductsService: Factory<StoreProductsService> {
        self { StoreProductsService() }
    }
}
