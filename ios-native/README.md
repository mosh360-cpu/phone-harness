# Native iPhone control

This target provides a free, device-local iPhone interface for Apple-supported
actions. It does not use macOS, iPhone Mirroring, adb, jailbreak, or a paid
phone service.

## What it can do

- Open an app or HTTPS URL.
- Create a Reminder with Apple EventKit.
- Copy text to the iPhone clipboard.
- Schedule a local notification.
- Open approved app and link schemes.
- Be called by Siri and the Shortcuts app.
- Run entirely on the iPhone after installation.

## iOS limits

iOS does not allow an ordinary app to inspect or tap arbitrary applications.
The app only exposes actions approved by Apple and the permissions granted by
the user. A jailbreak or private API would be required for arbitrary
cross-app control, and is not recommended.

## Build

Apple requires Xcode and an Apple Developer signing profile for this target.
After adding this source to a new iOS App project:

1. Set deployment target to iOS 17 or newer.
2. Add `AppIntents.swift` to the app target.
3. Enable **User Selected File** only if file access is needed.
4. Build and install the app on the iPhone.
5. Open the Shortcuts app and add the `Phone Harness` intents.
