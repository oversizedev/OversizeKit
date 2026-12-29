//
// Copyright © 2023 Alexander Romanov
// LocalNotificationView.swift
//

import OversizeKit
import OversizeNotificationService
import OversizeUI
import SwiftUI
import UserNotifications

#if !os(tvOS)
public struct LocalNotificationView: View {
    @Environment(\.dismiss) var dismiss
    @Binding private var selection: LocalNotificationTime
    @State private var isPendingNotification: Bool = false
    @StateObject var viewModel: LocalNotificationSetScreenViewModel
    private let saveAction: ((UUID?) -> Void)?

    public init(
        _ selection: Binding<LocalNotificationTime>,
        id: UUID,
        title: String,
        body: String,
        date: Date,
        userInfo: [AnyHashable: Any]? = nil,
        saveAction: ((UUID?) -> Void)? = nil
    ) {
        _viewModel = StateObject(wrappedValue: LocalNotificationSetScreenViewModel(
            id: id,
            date: date,
            title: title,
            body: body,
            userInfo: userInfo
        ))
        _selection = selection
        self.saveAction = saveAction
    }

    public var body: some View {
        switch viewModel.state {
        case .initial:
            contnent
                .task {
                    await viewModel.requestAccsess()
                }
        case .result:
            contnent
                .task {
                    let pendingStatus = await viewModel.fetchPandingNotification()
                    if pendingStatus {
                        isPendingNotification = true
                    }
                }
        case let .error(error):
            Layout("Notification") {
                OversizeUI.ErrorView(error: error)
            }
            .toolbarTitleDisplayMode(.inline)
            .toolbar {
                closeToolbarItem
            }
        }
    }

    public var contnent: some View {
        Layout("Notification") {
            Section {
                ForEach(LocalNotificationTime.allCases) { notificationTime in
                    Radio(notificationTime.title, isOn: selection.id == notificationTime.id) {
                        selection = notificationTime
                    }
                }
            }

            if isPendingNotification {
                Section {
                    Row("Delete notification") {
                        viewModel.deleteNotification()
                        saveAction?(nil)
                        isPendingNotification = false
                        dismiss()
                    } leading: {
                        Icon(Image.Base.delete)
                            .iconColor(Color.error)
                    }
                }
            }
        }
        .listLayoutStyle(.insetGrouped)
        .toolbarTitleDisplayMode(.inline)
        .toolbar {
            closeToolbarItem

            ToolbarItem(placement: .confirmationAction) {
                Button("Done", systemImage: "checkmark") {
                    Task {
                        await viewModel.setNotification(timeBefore: selection)
                        saveAction?(viewModel.id)
                        isPendingNotification = true
                        dismiss()
                    }
                }
                .labelStyle(.toolbar)
                .buttonStyle(.toolbarPrimary)
                #if !os(tvOS) && !os(watchOS)
                .keyboardShortcut(.defaultAction)
                #endif
            }
        }
    }

    private var closeToolbarItem: some ToolbarContent {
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
}

#Preview {
    NavigationStack {
        LocalNotificationView(
            .constant(.tenMinutesBefore),
            id: UUID(),
            title: "Reminder",
            body: "Time to review your notes",
            date: .now.addingTimeInterval(60 * 60)
        )
    }
}
#endif
