//
// Copyright © 2026 Alexander Romanov
// ContactsKitDemoView.swift, created on 19.09.2026
//

import EventKit
import OversizeContactsKit
import OversizeUI
import SwiftUI

struct ContactsKitDemoView: View {
    @State private var emails: [String] = []
    @State private var isShowContactsList = false
    @State private var isShowEmailPicker = false
    @State private var isShowAttendees = false

    private let eventStore = EKEventStore()

    var body: some View {
        Layout("Contacts") {
            Section("Screens") {
                Row("Contacts") {
                    isShowContactsList = true
                } leading: {
                    Image(systemName: "person.crop.circle")
                }
                .navigatable()
                .buttonStyle(.row)

                Row("Add invitees") {
                    isShowEmailPicker = true
                } leading: {
                    Image(systemName: "envelope")
                }
                .navigatable()
                .buttonStyle(.row)

                Row("Invitees") {
                    isShowAttendees = true
                } leading: {
                    Image(systemName: "person.2")
                }
                .navigatable()
                .buttonStyle(.row)
            }

            if !emails.isEmpty {
                Section("Selected") {
                    ForEach(emails, id: \.self) { email in
                        Row(email)
                    }
                }
            }
        }
        .listLayoutStyle(.insetGrouped)
        .sheet(isPresented: $isShowContactsList) {
            NavigationStack {
                ContactsListsView(emails: $emails)
            }
        }
        .sheet(isPresented: $isShowEmailPicker) {
            NavigationStack {
                EmailPickerView(selection: $emails)
            }
        }
        .sheet(isPresented: $isShowAttendees) {
            NavigationStack {
                AttendeesView(event: EKEvent(eventStore: eventStore))
            }
        }
    }
}

#Preview {
    NavigationStack {
        ContactsKitDemoView()
    }
    .appEnvironment()
}
