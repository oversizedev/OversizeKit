//
// Copyright © 2022 Alexander Romanov
// LauncherViewModel.swift
//

import Combine
import FactoryKit
import OversizeCore
import OversizeNetwork
import OversizeNotificationService
import OversizeServices
import OversizeStoreService
import OversizeUI
import SwiftUI
#if canImport(LocalAuthentication)
import LocalAuthentication
#endif

@MainActor
public final class LauncherViewModel: ObservableObject {
    @Injected(\.biometricService) var biometricService: BiometricServiceProtocol
    @Injected(\.appStateService) var appStateService: AppStateService
    @Injected(\.settingsService) var settingsService: SettingsServiceProtocol
    @Injected(\.appStoreReviewService) var reviewService: AppStoreReviewService
    @Injected(\.storeKitService) private var storeKitService: StoreKitService
    @Injected(\.storeProductsService) private var storeProductsService: StoreProductsService
    @Injected(\.networkService) var networkService
    #if !os(tvOS)
    @Injected(\.localNotificationService) private var localNotificationService: LocalNotificationServiceProtocol
    @Injected(\.saleNotificationService) private var saleNotificationService: SaleNotificationService
    #endif

    @AppStorage("AppState.PremiumState") var isPremium: Bool = false
    @AppStorage("AppState.SubscriptionsState") var subscriptionsState: RenewalState = .expired
    @AppStorage("AppState.LastClosedSpecialOfferSheet") var lastClosedSpecialOffer: Int = .init()
    @AppStorage("AppState.AppBackgroundDate") var appBackgroundDate: Date = .init()
    @Published public var pinCodeField: String = ""
    @Published public var authState: LockscreenViewState = .locked
    @Published var contentType: ContentType = .content
    @Published var activeFullScreenSheet: FullScreenSheet?
    @Published var isShowSplashScreen: Bool = true
    @Published var isNeedAuthCheking = false
    @Published private(set) var pendingSaleOfferId: Int?
    private var isReturningFromBackground = false
    private var saleOfferTask: Task<Void, Never>?
    private var notificationTaps: AnyCancellable?

    let firstRunAction: (() -> Void)?

    let appUpdateAction: ((String, String?) -> Void)?

    var pinCodeEnabled: Bool {
        UserDefaults.standard.bool(forKey: SettingsService.Keys.pinCodeEnabend)
    }

    var biometricEnabled: Bool {
        UserDefaults.standard.bool(forKey: SettingsService.Keys.biometricEnabled)
    }

    private var appLockTimeout: TimeInterval {
        UserDefaults.standard.object(forKey: SettingsService.Keys.appLockTimeout) as? TimeInterval ?? 60
    }

    var isShowLockscreen: Bool {
        if FeatureFlags.secure.lookscreen ?? false {
            if pinCodeEnabled || biometricEnabled, authState != .unlocked {
                true
            } else {
                false
            }
        } else {
            false
        }
    }

    public init(
        firstRunAction: (() -> Void)? = nil,
        appUpdateAction: ((String, String?) -> Void)? = nil
    ) {
        self.firstRunAction = firstRunAction
        self.appUpdateAction = appUpdateAction
        Container.shared.networkService.register {
            NetworkService(headers: .init(
                appBundleId: Info.App.bundleId,
                acceptLanguage: Info.App.localeIdentifier,
                appStoreId: Info.App.appStoreId,
                appVersion: Info.App.version?.description
            ))
        }
        notificationTaps = NotificationCenter.default
            .publisher(for: Notification.Name("Deeplink"))
            .receive(on: DispatchQueue.main)
            .compactMap { SaleNotificationPlan.offerId(from: $0.userInfo) }
            .sink { [weak self] offerId in
                self?.pendingSaleOfferId = offerId
            }
    }
}

extension LauncherViewModel {
    enum FullScreenSheet: Identifiable, Equatable {
        case payWall
        case rate
        case specialOffer(event: Components.Schemas.InAppPurchaseOffer)
        case whatsNew(version: Components.Schemas.Version)
        var id: Int {
            switch self {
            case .payWall: 1
            case .rate: 2
            case .specialOffer: 3
            case .whatsNew: 4
            }
        }
    }

    enum ContentType {
        case content, onboarding
    }
}

/// Lockscreen
public extension LauncherViewModel {
    func launcherSheetsCheck() async {
        await checkOnboarding()
        guard contentType != .onboarding else { return }
        await openPendingSaleOffer()
        await checkAppRate()
        await checkSpecialOffer()
    }

    func checkPassword() async {
        authState = .loading
        try? await Task.sleep(for: .seconds(0.5))

        let pinCode = await settingsService.getPINCode()
        if pinCodeField == pinCode {
            authState = .unlocked
            activeFullScreenSheet = nil
            Log.notice("Unlocked by PIN")
        } else {
            authState = .error
            pinCodeField = ""
            Log.error("PIN unlock failed")
        }
    }

    func appBiometricUnlock() async {
        let reason = "Auth in app"
        let authenticate = await biometricService.authenticating(reason: reason)
        if authenticate {
            authState = .unlocked
            activeFullScreenSheet = nil
            Log.notice("Unlocked by biometric")
        } else {
            Log.error("Biometric unlock failed")
            authState = .error
        }
    }

    func checkOnboarding() async {
        if !appStateService.isCompletedOnboarding {
            contentType = .onboarding
            Log.notice("Onboarding shown")
        }
    }

    func setPayWall() {
        activeFullScreenSheet = nil
        delay(time: 0.2) {
            Task { @MainActor in
                guard self.activeFullScreenSheet == nil else { return }
                self.activeFullScreenSheet = .payWall
                Log.notice("Paywall shown")
            }
        }
    }

    func checkAppRate() async {
        guard Info.App.appStoreId != nil else { return }
        if await reviewService.isShowReviewSheet, activeFullScreenSheet == nil {
            activeFullScreenSheet = .rate
            Log.notice("App rate shown")
        }
    }

    func checkDateInSelectedPeriod(startDate: Date, endDate: Date) -> Bool {
        if startDate < endDate {
            (startDate ... endDate).contains(Date())
        } else {
            false
        }
    }

    func checkSpecialOffer() async {
        if StoreConfiguration.isStoreAvailable, !isPremium, activeFullScreenSheet == nil {
            await fetchAndSetSpecialOffer()
        }
    }

    @Sendable func onAppear() async {
        isShowSplashScreen = false
        if appStateService.appRunCount == 0 {
            firstRunAction?()
        } else if appStateService.lastRunVersion != Info.App.version?.description {
            appUpdateAction?(appStateService.lastRunVersion, Info.App.version?.description)
            if Info.App.version?.isMajor == true || Info.App.version?.isMinor == true {
                await fetchAndShowWhatsNew()
            }
        }

        appStateService.appRun()

        await checkPremium()
        await syncSaleNotifications()
    }

    func fetchAndShowWhatsNew() async {
        guard let appStoreID = Info.App.appStoreId,
              let currentVersion = Info.App.version else { return }
        let result = await networkService.fetchAppUpdate(appId: appStoreID, version: currentVersion.description)
        switch result {
        case let .success(version):
            activeFullScreenSheet = .whatsNew(version: version)
            Log.notice("App update screen shown")
        case let .failure(error):
            Log.error("Loading app update failed", error: error)
        }
    }

    func onScenePhaseChange(_ scenePhase: ScenePhase) {
        switch scenePhase {
        case .inactive:
            Log.debug("App inactive")
        case .background:
            Log.debug("App background")
            appBackgroundDate = Date()
            pinCodeField = ""
            isNeedAuthCheking = true
            isReturningFromBackground = true
        case .active:
            Log.debug("App active")
            if isNeedAuthCheking, appBackgroundDate.addingTimeInterval(appLockTimeout) < Date() {
                authState = .locked
                isNeedAuthCheking = false
            }
            if isReturningFromBackground {
                isReturningFromBackground = false
                Task { await syncSaleNotifications() }
            }
        @unknown default:
            break
        }
    }

    func onCompeteOnboarding(_ isCompletedOnboarding: Bool) {
        guard isCompletedOnboarding else {
            contentType = .onboarding
            return
        }
        contentType = .content
        if StoreConfiguration.isStoreAvailable, !isPremium {
            Task { await showPayWallIfProductsLoaded() }
        }
    }

    func checkPremium() async {
        guard StoreConfiguration.isStoreAvailable else {
            Log.warning("Store is not configured, purchases are disabled")
            return
        }
        guard let appStoreID = Info.App.appStoreId else {
            Log.warning("Not found App Store ID, premium status is not checked")
            return
        }
        let productIdsResult = await networkService.fetchAppStoreProductIds(appId: appStoreID)

        guard let productIds = productIdsResult.successResult else {
            Log.error("Not loaded product IDs")
            return
        }

        let status = await storeKitService.fetchPremiumAndSubscriptionsStatus(productIds: productIds)

        guard let premiumStatus = status.0 else {
            Log.warning("Could not fetch premium status")
            return
        }

        isPremium = premiumStatus
        Log.debug("\(premiumStatus ? "User Premium status" : "User Free status")")

        if let subscriptionStatus = status.1 {
            if #available(iOS 15.4, macOS 12.3, *) {
                Log.info("Subscription: \(subscriptionStatus.localizedDescription)")
            }
            subscriptionsState = subscriptionStatus
        }
    }

    private func showPayWallIfProductsLoaded() async {
        switch await storeProductsService.fetchProducts() {
        case let .success(products):
            guard products.hasPremiumProducts, contentType == .content, !isPremium, activeFullScreenSheet == nil else { return }
            setPayWall()
        case let .failure(error):
            Log.error("Paywall not shown: products not loaded", error: error)
        }
    }

    private func isOfferProductLoaded() async -> Bool {
        switch await storeProductsService.fetchProducts() {
        case let .success(products):
            if !products.hasOffer {
                Log.warning("Offer not shown: no offer products")
            }
            return products.hasOffer
        case let .failure(error):
            Log.error("Offer not shown: products not loaded", error: error)
            return false
        }
    }

    func syncSaleNotifications() async {
        #if !os(tvOS)
        await saleNotificationService.sync()
        #endif
    }

    func openPendingSaleOffer() async {
        if let saleOfferTask {
            return await saleOfferTask.value
        }
        if case let .specialOffer(event) = activeFullScreenSheet, event.id == pendingSaleOfferId {
            pendingSaleOfferId = nil
        }
        guard let offerId = pendingSaleOfferId, isReadyForSaleOffer else { return }
        pendingSaleOfferId = nil
        let task = Task {
            defer { saleOfferTask = nil }
            await openSaleOffer(id: offerId)
        }
        saleOfferTask = task
        await task.value
    }

    private func openSaleOffer(id: Int) async {
        guard StoreConfiguration.isStoreAvailable, !isPremium,
              case let .success(offers) = await networkService.fetchSpecialOffers(),
              let offer = offers.first(where: { $0.id == id }),
              checkDateInSelectedPeriod(startDate: offer.startDate, endDate: offer.endDate),
              await isOfferProductLoaded()
        else { return }
        guard isReadyForSaleOffer else {
            pendingSaleOfferId = id
            return
        }
        activeFullScreenSheet = .specialOffer(event: offer)
        Log.notice("Offer opened from notification")
    }

    private var isReadyForSaleOffer: Bool {
        guard contentType == .content, !isShowLockscreen else { return false }
        switch activeFullScreenSheet {
        case nil, .specialOffer: return true
        default: return false
        }
    }

    func fetchAndSetSpecialOffer() async {
        let result = await networkService.fetchSpecialOffers()
        switch result {
        case let .success(offers):
            Log.info("Offers loaded")
            let activeOffers = offers.filter { checkDateInSelectedPeriod(startDate: $0.startDate, endDate: $0.endDate) }
            let announcedOfferId = AnnouncedSaleOfferStorage().announcedOfferId(now: Date())
            let announcedOffer = activeOffers.first { $0.id == announcedOfferId && $0.id != lastClosedSpecialOffer }
            guard let offer = announcedOffer ?? activeOffers.first,
                  offer.id != lastClosedSpecialOffer,
                  await isOfferProductLoaded(),
                  !isPremium,
                  activeFullScreenSheet == nil,
                  pendingSaleOfferId == nil,
                  saleOfferTask == nil
            else { return }
            activeFullScreenSheet = .specialOffer(event: offer)
            Log.notice("Offer shown")
        case let .failure(error):
            Log.error("Loading special offers failed", error: error)
        }
    }
}
