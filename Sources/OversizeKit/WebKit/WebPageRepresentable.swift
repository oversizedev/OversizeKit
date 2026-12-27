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
    private func makeWebView() -> WKWebView {
        WKWebView()
    }

    @MainActor
    private func load(in webView: WKWebView) {
        webView.load(URLRequest(url: url))
    }
}

#if os(iOS)
extension WebPageRepresentable: UIViewRepresentable {
    func makeUIView(context _: Context) -> WKWebView {
        makeWebView()
    }

    func updateUIView(_ webView: WKWebView, context _: Context) {
        load(in: webView)
    }
}
#else
extension WebPageRepresentable: NSViewRepresentable {
    func makeNSView(context _: Context) -> WKWebView {
        makeWebView()
    }

    func updateNSView(_ webView: WKWebView, context _: Context) {
        load(in: webView)
    }
}
#endif
#endif
