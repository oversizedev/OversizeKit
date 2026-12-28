//
// Copyright © 2023 Alexander Romanov
// AttachmentView.swift
//

import OversizeUI
import SwiftUI

public struct AttachmentView: View {
    @Environment(\.dismiss) var dismiss

    public init() {}

    public var body: some View {
        Layout("Attachment") {
            Section {
                Row("Add investment") {
                    Image.Base.attach
                        .icon()
                }

                Row("Add link") {
                    Image.Base.link
                        .icon()
                }
            }
        }
        .listLayoutStyle(.insetGrouped)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close", systemImage: "xmark", role: .cancel) {
                    dismiss()
                }
                .labelStyle(.toolbar)
                .buttonStyle(.toolbarSecondary)
                #if !os(tvOS) && !os(watchOS)
                .keyboardShortcut(.cancelAction)
                #endif
            }
        }
        .toolbarTitleDisplayMode(.inline)
    }
}

#Preview {
    AttachmentView()
}
