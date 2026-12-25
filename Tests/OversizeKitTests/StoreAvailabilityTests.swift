//
// Copyright © 2026 Alexander Romanov
// StoreAvailabilityTests.swift, created on 25.12.2026
//

import OversizeCore
@testable import OversizeKit
import Testing

@Suite("Store availability")
@MainActor
struct StoreAvailabilityTests {
    @Test("Store needs an App Store ID or product identifiers", arguments: [nil, true] as [Bool?])
    func identifiersMakeStoreAvailable(isStoreKitEnabled: Bool?) {
        #expect(StoreConfiguration.isStoreAvailable(isStoreKitEnabled: isStoreKitEnabled, appStoreId: "1", productIdentifiers: []))
        #expect(StoreConfiguration.isStoreAvailable(isStoreKitEnabled: isStoreKitEnabled, appStoreId: nil, productIdentifiers: ["yearly"]))
        #expect(!StoreConfiguration.isStoreAvailable(isStoreKitEnabled: isStoreKitEnabled, appStoreId: nil, productIdentifiers: []))
        #expect(!StoreConfiguration.isStoreAvailable(isStoreKitEnabled: isStoreKitEnabled, appStoreId: "", productIdentifiers: []))
    }

    @Test("Disabled StoreKit flag turns the store off")
    func disabledFlagMakesStoreUnavailable() {
        #expect(!StoreConfiguration.isStoreAvailable(isStoreKitEnabled: false, appStoreId: "1", productIdentifiers: ["yearly"]))
    }

    @Test("Configured identifiers are used without a request")
    func configuredIdentifiersComeFirst() async throws {
        let result = await StoreProductsService.productIdentifiers(configured: ["local"], appStoreId: "1") { _ in
            Issue.record("Unexpected request")
            return .success(["remote"])
        }
        #expect(try result.get() == ["local"])
    }

    @Test("Identifiers are requested when none are configured")
    func identifiersFallBackToServer() async throws {
        let result = await StoreProductsService.productIdentifiers(configured: [], appStoreId: "1") { _ in
            .success(["remote"])
        }
        #expect(try result.get() == ["remote"])
    }

    @Test("Missing App Store ID fails without a request")
    func missingAppStoreIdFails() async {
        let result = await StoreProductsService.productIdentifiers(configured: [], appStoreId: nil) { _ in
            Issue.record("Unexpected request")
            return .success(["remote"])
        }
        #expect(throws: CustomError.self) { try result.get() }
    }

    @Test("Empty server response and request errors are failures")
    func emptyAndFailedResponses() async {
        let empty = await StoreProductsService.productIdentifiers(configured: [], appStoreId: "1") { _ in .success([]) }
        #expect(throws: CustomError.self) { try empty.get() }

        let failed = await StoreProductsService.productIdentifiers(configured: [], appStoreId: "1") { _ in
            .failure(NetworkError.noConnection)
        }
        #expect(throws: NetworkError.self) { try failed.get() }
    }
}
