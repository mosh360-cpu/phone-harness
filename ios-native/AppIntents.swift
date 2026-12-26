import AppIntents
import EventKit
import SwiftUI
import UIKit

struct PhoneHarnessApp: App {
    var body: some Scene {
        WindowGroup {
            Text("Phone Harness")
        }
    }
}

struct OpenPhoneURLIntent: AppIntent {
    static let title: LocalizedStringResource = "Open Phone URL"
    static let openAppWhenRun = false

    @Parameter(title: "URL")
    var urlString: String

    func perform() async throws -> some IntentResult {
        guard let url = URL(string: urlString),
              url.scheme == "https" || url.scheme == "http" else {
            throw NSError(
                domain: "PhoneHarness",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Only HTTP and HTTPS URLs are allowed."]
            )
        }

        await UIApplication.shared.open(url)
        return .result()
    }
}

struct CreateReminderIntent: AppIntent {
    static let title: LocalizedStringResource = "Create Reminder"
    static let openAppWhenRun = false

    @Parameter(title: "Title")
    var title: String

    @Parameter(title: "Notes", default: "")
    var notes: String

    func perform() async throws -> some IntentResult {
        let store = EKEventStore()
        let granted = try await store.requestFullAccessToReminders()
        guard granted else {
            throw NSError(
                domain: "PhoneHarness",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "Reminder access was not granted."]
            )
        }

        guard let calendar = store.defaultCalendarForNewReminders() else {
            throw NSError(
                domain: "PhoneHarness",
                code: 3,
                userInfo: [NSLocalizedDescriptionKey: "Could not create a reminder."]
            )
        }

        let reminder = EKReminder(eventStore: store)
        reminder.calendar = calendar
        reminder.title = title
        reminder.notes = notes
        try store.save(reminder, commit: true)
        return .result()
    }
}

struct PhoneHarnessShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenPhoneURLIntent(),
            phrases: [
                "Open a URL with \(.applicationName)",
                "Open \(.applicationName) URL"
            ],
            shortTitle: "Open URL",
            systemImageName: "safari"
        )
        AppShortcut(
            intent: CreateReminderIntent(),
            phrases: [
                "Create a reminder with \(.applicationName)",
                "Add reminder in \(.applicationName)"
            ],
            shortTitle: "Create Reminder",
            systemImageName: "checklist"
        )
    }
}
