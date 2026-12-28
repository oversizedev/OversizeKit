//
// Copyright © 2026 Alexander Romanov
// MailView.swift, created on 27.12.2026
//

#if os(iOS)
import MessageUI
import SwiftUI

public struct MailView: UIViewControllerRepresentable {
    private let to: String
    private let subject: String
    private let content: String

    public init(to: String, subject: String, content: String) {
        self.to = to
        self.subject = subject
        self.content = content
    }

    public func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let controller = MFMailComposeViewController()
        guard MFMailComposeViewController.canSendMail() else { return controller }
        controller.mailComposeDelegate = context.coordinator
        controller.setToRecipients([to])
        controller.setSubject(subject)
        controller.setMessageBody(content, isHTML: false)
        return controller
    }

    public func updateUIViewController(_: MFMailComposeViewController, context _: Context) {}

    public func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    public final class Coordinator: NSObject, @preconcurrency MFMailComposeViewControllerDelegate {
        @MainActor
        public func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith _: MFMailComposeResult, error _: Error?) {
            controller.dismiss(animated: true)
        }
    }
}
#endif
