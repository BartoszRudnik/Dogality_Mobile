import json
import os
from pathlib import Path
import plistlib
import shutil
import subprocess
import sys
import tempfile
import unittest


class ConfigTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        tool = Path(__file__).resolve().parent
        shutil.copytree(tool / "config", self.root / "tool/config")
        shutil.copy(tool / "configure.py", self.root / "tool")
        for path in ["ios/Runner", "android/app", ".dogality"]:
            (self.root / path).mkdir(parents=True)
        self.keys = json.loads((tool / "config/keys.example.json").read_text())
        for name in self.keys:
            prefix = "AIza" if name.startswith("FIREBASE") else (
                "appl_" if "IOS" in name else "goog_"
            )
            self.keys[name] = prefix + "example_" + name
        self.keys["RC_WEBHOOK_SECRET"] = "server-only"
        (self.root / ".dogality/keys.json").write_text(json.dumps(self.keys))

    def generate(self, platform, **env):
        return subprocess.run(
            [sys.executable, "tool/configure.py", platform], cwd=self.root,
            env={"PATH": os.defpath, **env}, capture_output=True, text=True,
        )

    def test_platform_isolation_and_native_values(self):
        for platform in ["ios", "android", "web"]:
            name = f"FIREBASE_{platform.upper()}_API_KEY"
            key = "AIza" + "override_value"
            result = self.generate(platform, **{name: key})
            self.assertEqual(result.returncode, 0, result.stderr)
            defines = json.loads((self.root / f".dogality/{platform}.json").read_text())
            expected = {name: key}
            if platform != "web":
                rc = f"REVENUECAT_{platform.upper()}_API_KEY"
                expected[rc] = self.keys[rc]
            self.assertEqual(defines, expected)
        ios = plistlib.loads((self.root / "ios/Runner/GoogleService-Info.plist").read_bytes())
        android = json.loads((self.root / "android/app/google-services.json").read_text())
        self.assertEqual(ios["API_KEY"], key)
        self.assertEqual(android["client"][0]["api_key"][0]["current_key"], key)

    def test_ios_cloud_without_local_files(self):
        (self.root / ".dogality/keys.json").unlink()
        (self.root / ".dogality").rmdir()
        firebase = self.keys["FIREBASE_IOS_API_KEY"]
        revenuecat = self.keys["REVENUECAT_IOS_API_KEY"]
        for value in [firebase, f'  "{firebase}",\n', f'"FIREBASE_IOS_API_KEY": "{firebase}",']:
            result = self.generate(
                "ios", FIREBASE_IOS_API_KEY=value,
                REVENUECAT_IOS_API_KEY=f"REVENUECAT_IOS_API_KEY='{revenuecat}'\r\n",
            )
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(result.stdout + result.stderr, "")
            self.assertEqual(json.loads((self.root / ".dogality/ios.json").read_text()), {
                "FIREBASE_IOS_API_KEY": firebase, "REVENUECAT_IOS_API_KEY": revenuecat,
            })
            plist = self.root / "ios/Runner/GoogleService-Info.plist"
            self.assertEqual(plistlib.loads(plist.read_bytes())["API_KEY"], firebase)

    def test_cloud_reports_all_errors_without_values(self):
        (self.root / ".dogality/keys.json").unlink()
        result = self.generate("ios", REVENUECAT_IOS_API_KEY="   ")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("FIREBASE_IOS_API_KEY is missing", result.stderr)
        self.assertIn("REVENUECAT_IOS_API_KEY is empty", result.stderr)
        self.assertFalse((self.root / ".dogality/ios.json").exists())

    def test_invalid_key_is_never_logged_or_written(self):
        for value in ["", "sk_private_example"]:
            result = self.generate("ios", REVENUECAT_IOS_API_KEY=value)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("REVENUECAT_IOS_API_KEY", result.stderr)
            self.assertNotIn("sk_private_example", result.stderr + result.stdout)
            self.assertFalse((self.root / "ios/Runner/GoogleService-Info.plist").exists())
            self.assertFalse((self.root / ".dogality/ios.json").exists())


if __name__ == "__main__":
    unittest.main()
