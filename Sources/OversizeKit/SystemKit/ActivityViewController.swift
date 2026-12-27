//
// Copyright © 2026 Alexander Romanov
// ActivityViewController.swift, created on 27.12.2026
//

#if os(iOS)
import SwiftUI
import UIKit

public struct ActivityViewController: UIViewControllerRepresentable {
    private let activityItems: [Any]
    private let applicationActivities: [UIActivity]?

    public init(activityItems: [Any], applicationActivities: [UIActivity]? = nil) {
        self.activityItems = activityItems
        self.applicationActivities = applicationActivities
    }

    public func makeUIViewController(context _: Context) -> UIActivityViewController {
        UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: applicationActivities
        )
    }

    public func updateUIViewController(_: UIActivityViewController, context _: Context) {}
}
#endif
