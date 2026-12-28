//
// Copyright © 2026 Alexander Romanov
// WebPageRepresentable.swift, created on 27.12.2026
//

#if os(iOS) || os(macOS)
import SwiftUI
import WebKit

struct WebPageRepresentable {
    let url: URL

    @MainActor
    final class Coordinator {
        var requestedURL: URL?
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    @MainActor
    private func makeWebView() -> WKWebView {
        WKWebView()
    }

    @MainActor
    private func loadIfNeeded(in webView: WKWebView, coordinator: Coordinator) {
        guard coordinator.requestedURL != url else { return }
        coordinator.requestedURL = url
        webView.load(URLRequest(url: url))
    }
}

#if os(iOS)
extension WebPageRepresentable: UIViewRepresentable {
    func makeUIView(context _: Context) -> WKWebView {
        makeWebView()
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        loadIfNeeded(in: webView, coordinator: context.coordinator)
    }
}
#else
extension WebPageRepresentable: NSViewRepresentable {
    func makeNSView(context _: Context) -> WKWebView {
        makeWebView()
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        loadIfNeeded(in: webView, coordinator: context.coordinator)
    }
}
#endif
#endif
