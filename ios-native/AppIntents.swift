import AppIntents
import EventKit
import SwiftUI
import UIKit
import UserNotifications

@main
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

struct CopyPhoneTextIntent: AppIntent {
    static let title: LocalizedStringResource = "Copy Text"
    static let openAppWhenRun = false

    @Parameter(title: "Text")
    var text: String

    func perform() async throws -> some IntentResult {
        UIPasteboard.general.string = text
        return .result()
    }
}

struct SendPhoneNotificationIntent: AppIntent {
    static let title: LocalizedStringResource = "Send Phone Notification"
    static let openAppWhenRun = false

    @Parameter(title: "Title")
    var title: String

    @Parameter(title: "Message")
    var message: String

    func perform() async throws -> some IntentResult {
        let center = UNUserNotificationCenter.current()
        let granted = try await center.requestAuthorization(options: [.alert, .sound])
        guard granted else {
            throw NSError(
                domain: "PhoneHarness",
                code: 4,
                userInfo: [NSLocalizedDescriptionKey: "Notification access was not granted."]
            )
        }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = message

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: 1,
            repeats: false
        )
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )
        try await center.add(request)
        return .result()
    }
}

struct OpenPhoneAppIntent: AppIntent {
    static let title: LocalizedStringResource = "Open App or Link"
    static let openAppWhenRun = false

    @Parameter(title: "URL")
    var urlString: String

    func perform() async throws -> some IntentResult {
        guard let url = URL(string: urlString),
              let scheme = url.scheme?.lowercased(),
              ["http", "https", "tel", "sms", "mailto", "maps", "shortcuts"].contains(scheme) else {
            throw NSError(
                domain: "PhoneHarness",
                code: 5,
                userInfo: [NSLocalizedDescriptionKey: "Unsupported app or link scheme."]
            )
        }

        await UIApplication.shared.open(url)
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
        AppShortcut(
            intent: CopyPhoneTextIntent(),
            phrases: [
                "Copy text with \(.applicationName)"
            ],
            shortTitle: "Copy Text",
            systemImageName: "doc.on.clipboard"
        )
        AppShortcut(
            intent: SendPhoneNotificationIntent(),
            phrases: [
                "Send a notification with \(.applicationName)"
            ],
            shortTitle: "Notification",
            systemImageName: "bell"
        )
        AppShortcut(
            intent: OpenPhoneAppIntent(),
            phrases: [
                "Open an app or link with \(.applicationName)"
            ],
            shortTitle: "Open App or Link",
            systemImageName: "arrow.up.right.app"
        )
    }
}
