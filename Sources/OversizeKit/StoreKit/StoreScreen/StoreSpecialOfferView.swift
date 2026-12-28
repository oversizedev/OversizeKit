//
// Copyright © 2023 Alexander Romanov
// StoreSpecialOfferView.swift
//

import NavigatorUI
import OversizeCore
import OversizeLocalizable
import OversizeNetwork
import OversizeResources
import OversizeServices
import OversizeStoreService
import OversizeUI
import SwiftUI

public struct StoreSpecialOfferView: View {
    @Environment(\.navigator) private var navigator: Navigator
    @Environment(\.dismiss) private var dismiss
    @Environment(\.platform) private var platform
    @Environment(\.isPremium) private var isPremium
    @StateObject private var viewModel: StoreViewModel
    @AppStorage("AppState.LastClosedSpecialOfferSheet") private var lastClosedSpecialOffer: Int = .init()

    @State private var isShowAllPlans = false
    @State private var offset: CGFloat = 0
    private let event: Components.Schemas.InAppPurchaseOffer

    @State var trialDaysPeriodText: String = ""
    @State var salePercent: Decimal = 0
    @State private var contentHeight: CGFloat = 0

    private var heroHeight: CGFloat? {
        contentHeight > 0 ? contentHeight : nil
    }

    public init(event: Components.Schemas.InAppPurchaseOffer) {
        self.event = event
        _viewModel = StateObject(wrappedValue: StoreViewModel(specialOfferMode: true))
    }

    public var body: some View {
        #if os(iOS) || os(macOS)
        LayoutView(badgeText, onScroll: handleOffset) {
            content
        } background: {
            LinearGradient(
                colors: [
                    .backgroundPrimary,
                    .backgroundSecondary,
                ],
                startPoint: .top,
                endPoint: .center
            )
        }
        .toolbarTitleDisplayMode(.inline)
        .readSize { contentHeight = $0.height }
        .safeAreaBarBottom {
            VStack(spacing: .small) {
                productsLust
                    .padding(.horizontal, .medium)
                    #if os(macOS)
                    .padding(.bottom, .medium)
                    #endif

                #if os(iOS)
                if viewModel.state.isResult {
                    StorePaymentButtonBar(showDescription: false)
                        .environmentObject(viewModel)
                        .padding(.horizontal, .small)
                }
                #endif
            }
        }
        .scrollEdgeEffectStyle(.soft)
        .toolbar(content: { toolbarContent })
        .onChange(of: isPremium) { _, status in
            if status {
                closeScreen()
            }
        }
        .task {
            await viewModel.fetchData()
        }
        #else
        EmptyView()
        #endif
    }

    @ViewBuilder
    var content: some View {
        switch viewModel.state {
        case .idle:
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
                Spacer()
            }
        case .loading:
            ProgressView()
        case let .result(data):
            content(data: data)
                .background {
                    effectsView
                }
        case let .error(error):
            StoreInstructionsErrorView(
                error: error,
                isRetrying: viewModel.isRefetching,
                retryAction: viewModel.isStoreAvailable ? {
                    await viewModel.fetchData()
                } : nil,
                continueAction: {
                    closeOffer()
                }
            )
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        #if !os(macOS) && !os(watchOS)
        ToolbarItemGroup(placement: .cancellationAction) {
            Button {
                closeOffer()
            } label: {
                Image.Base.close.icon()
            }
        }

        if #available(iOS 26.0, *) {
            ToolbarItem(placement: .principal) {
                PremiumLabel(
                    image: Resource.Store.zap,
                    text: viewModel.productsState.result?.banner.badge ?? "",
                    size: .medium
                )
            }
        }

        #elseif os(watchOS)
        ToolbarItem(placement: .cancellationAction) {
            Button {
                closeOffer()
            } label: {
                Image.Base.close.icon()
            }
        }
        #else
        ToolbarItem(placement: .cancellationAction) {
            Button("Close") {
                closeOffer()
            }
            .keyboardShortcut(.cancelAction)
            .controlSize(.large)
        }

        if viewModel.state.isResult {
            ToolbarItem(placement: .primaryAction) {
                StorePaymentToolbarButton()
                    .keyboardShortcut(.defaultAction)
                    .controlSize(.large)
                    .environmentObject(viewModel)
            }
        }
        #endif
    }

    @ViewBuilder
    var effectsView: some View {
        switch event.effect {
        case .snow:
            EmptyView()
        default:
            EmptyView()
        }
    }

    func handleOffset(_ scrollOffset: CGPoint, visibleHeaderRatio _: CGFloat) {
        offset = -scrollOffset.y
        // visibleRatio = visibleHeaderRatio
    }

    private func closeOffer() {
        if case .error = viewModel.state {
            closeScreen()
            return
        }
        lastClosedSpecialOffer = event.id
        closeScreen()
    }

    private func closeScreen() {
        if !navigator.dismiss() {
            dismiss()
        }
    }

    var imageSize: CGFloat {
        #if os(macOS)
        160
        #else
        if contentHeight > 340 {
            200
        } else if contentHeight > 260 {
            160
        } else {
            64
        }
        #endif
    }

    private func content(data: StoreKitProducts) -> some View {
        ScrollViewReader { value in
            VStack(spacing: .medium) {
                VStack(spacing: .zero) {
                    Text("")
                        #if os(macOS)
                        .padding(.vertical, .medium)
                        #else
                        .offset(y: -32)
                        #endif

                    if platform == .macOS || contentHeight > 400 {
                        Spacer()
                    }

                    if let imageURLString = event.imageUrl, let imageURL = URL(string: imageURLString) {
                        CachedAsyncImage(url: imageURL, urlCache: .imageCache) { image in
                            image
                                .resizable()
                                .frame(width: imageSize, height: imageSize)
                        } placeholder: {
                            Circle()
                                .fill(Color.surfaceTertiary)
                                .frame(width: imageSize, height: imageSize)
                        }
                        .padding(.bottom, .small)
                        .zIndex(999_999_999)
                    }
                    titleTexts

                    if viewModel.isFeaturesAvailable {
                        Button {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                withAnimation {
                                    value.scrollTo(10, anchor: .top)
                                }
                            }
                        } label: {
                            Text("What gives a subscription?")
                        }
                        .buttonStyle(.quaternary)
                        .accent(true)
                        .padding(.bottom, contentHeight > 300 ? .small : .zero)
                    }

                    Spacer()
                }
                #if os(iOS)
                .frame(height: heroHeight)
                #endif
                .overlay(alignment: .bottom) {
                    ScrollArrow(width: 30, offset: -5 + (offset * 0.05))
                        .stroke(style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .foregroundColor(.onSurfacePrimary.opacity(0.3))
                        .frame(width: 30, height: 30)
                        .padding(.bottom, .small)
                }

                if viewModel.isFeaturesAvailable {
                    VStack(spacing: .zero) {
                        Text("Additional features in\nthe subscription")
                            .title()
                            .onBackgroundPrimary()
                            .multilineTextAlignment(.center)
                            .fixedSize()
                            .padding(.top, .large)

                        StoreFeaturesLargeView()
                    }
                    .paddingContent()
                    .environmentObject(viewModel)
                    .id(10)
                }

                SubscriptionPrivacyView(
                    subscriptionsName: viewModel.productsState.result?.banner.badge ?? "",
                    products: data
                )
                .padding(.horizontal, .medium)
                .padding(.bottom, .large)
            }
            .task {
                await viewModel.updateSubscriptionStatus(products: data)
            }
            .onChange(of: data.purchasedAutoRenewable) { _, _ in
                Task {
                    await viewModel.updateSubscriptionStatus(products: data)
                }
            }
        }
    }

    var titleTexts: some View {
        VStack(spacing: .zero) {
            Text(badgeText.uppercased())
                .footnote(.semibold)
                .onBackgroundSecondary()
                .padding(.bottom, .xxxSmall)

            Text(headline)
                .title(.bold)
                .foregroundColor(.onSurfacePrimary)
                .frame(maxWidth: .infinity, alignment: .center)

            Text(event.title)
                .largeTitle(.heavy)
                .foregroundColor(titleColor)

            Text(description)
                .foregroundColor(.onSurfaceSecondary)
                .headline(.regular)
                .padding(.top, .xSmall)
        }
        .multilineTextAlignment(.center)
        .background {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(LinearGradient(
                    stops: [
                        .init(color: Color.surfaceSecondary, location: 0),
                        .init(color: Color.surfaceSecondary.opacity(0), location: 0.7),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                stops: [
                                    .init(color: Color.surfaceTertiary, location: 0),
                                    .init(color: Color.surfaceSecondary.opacity(0), location: 0.7),
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 2
                        )
                )
                .padding(.top, -54)
                .padding(.bottom, -100)
        }
        .padding(.horizontal, .small)
    }

    var badgeText: String {
        if let badge = event.badge {
            textPrepere(badge)
        } else {
            ""
        }
    }

    var headline: String {
        if let headline = event.headline {
            textPrepere(headline)
        } else {
            ""
        }
    }

    var titleColor: Color {
        if let accentColor = event.accentColor {
            Color(hex: accentColor)
        } else {
            Color.onBackgroundPrimary
        }
    }

    var description: String {
        if let description = event.description {
            textPrepere(description)
        } else {
            ""
        }
    }

    func textPrepere(_ text: String) -> String {
        text
            .replacingOccurrences(of: "<salePercent>", with: salePercent.toString)
            .replacingOccurrences(of: "<freeDays> days", with: trialDaysPeriodText)
            .replacingOccurrences(of: "<freeDays>", with: trialDaysPeriodText)
            .replacingOccurrences(of: "<subscriptionName>", with: viewModel.productsState.result?.banner.badge ?? "")
    }

    @ViewBuilder
    var productsLust: some View {
        if case let .result(data) = viewModel.state {
            VStack(spacing: .small) {
                ForEach(viewModel.availableSubscriptions) { product in
                    if product.isOffer {
                        StoreProductView(product: product, products: data, isSelected: .constant(false)) {
                            Task {
                                await viewModel.buy(product: product)
                            }
                        }
                        .onAppear {
                            if product.type == .autoRenewable, let offer = product.subscription?.introductoryOffer {
                                trialDaysPeriodText = viewModel.storeKitService.daysLabel(offer.period.value, unit: offer.period.unit)
                                salePercent = viewModel.storeKitService.salePercent(product: product, products: data)
                            }
                        }
                    }
                }
                ForEach(data.nonConsumable) { product in
                    if product.isOffer {
                        StoreProductView(product: product, products: data, isSelected: .constant(false)) {
                            Task {
                                await viewModel.buy(product: product)
                            }
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    StoreSpecialOfferView(
        event: .init(
            id: 1,
            badge: "Limited",
            title: "Special offer",
            headline: "Get all features",
            description: "Unlock every feature at a reduced price",
            startDate: .now,
            endDate: .now.addingTimeInterval(7 * 24 * 60 * 60)
        )
    )
}
