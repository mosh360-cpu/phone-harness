import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = str(ROOT / "src")
sys.path.insert(0, SRC)


class NativeIosScaffold(unittest.TestCase):
    def test_native_ios_source_contains_supported_intents(self):
        source = (ROOT / "ios-native" / "AppIntents.swift").read_text()
        for symbol in (
            "OpenPhoneURLIntent",
            "CreateReminderIntent",
            "PhoneHarnessShortcuts",
            "requestFullAccessToReminders",
            "CopyPhoneTextIntent",
            "SendPhoneNotificationIntent",
            "OpenPhoneAppIntent",
        ):
            self.assertIn(symbol, source)

    def test_native_ios_source_documents_platform_limits(self):
        readme = (ROOT / "ios-native" / "README.md").read_text()
        self.assertIn("macOS", readme)
        self.assertIn("jailbreak", readme)
        self.assertIn("Siri", readme)

    def test_native_ios_source_restricts_urls_to_http(self):
        source = (ROOT / "ios-native" / "AppIntents.swift").read_text()
        self.assertIn('url.scheme == "https"', source)
        self.assertIn('url.scheme == "http"', source)

    def test_native_ios_source_contains_local_actions(self):
        source = (ROOT / "ios-native" / "AppIntents.swift").read_text()
        self.assertIn("UIPasteboard.general.string", source)
        self.assertIn("UNUserNotificationCenter.current()", source)
        self.assertIn("UNTimeIntervalNotificationTrigger", source)


if __name__ == "__main__":
    unittest.main()
