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

    def test_native_ios_project_scaffold_is_present(self):
        self.assertTrue((ROOT / "ios-native" / "project.yml").is_file())
        self.assertTrue((ROOT / "ios-native" / "Info.plist").is_file())
        self.assertTrue((ROOT / "ios-native" / "setup-macos.sh").is_file())
        self.assertTrue((ROOT / ".github" / "workflows" / "native-ios.yml").is_file())

    def test_direct_iphone_pwa_is_present(self):
        pwa = ROOT / "docs" / "iphone-pwa"
        for name in ("index.html", "app.js", "styles.css", "manifest.webmanifest", "sw.js"):
            self.assertTrue((pwa / name).is_file())
        self.assertTrue((ROOT / ".github" / "workflows" / "pages.yml").is_file())


if __name__ == "__main__":
    unittest.main()
