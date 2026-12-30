"""Generate native Firebase config and platform-specific Flutter defines."""
import argparse
import json
import os
from pathlib import Path
import re
import tempfile

ROOT = Path(__file__).resolve().parents[1]
LOCAL = ROOT / ".dogality"
NATIVE = {
    "ios": "ios/Runner/GoogleService-Info.plist",
    "android": "android/app/google-services.json",
}


def write_private(path, content):
    with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, delete=False) as f:
        f.write(content)
    os.replace(f.name, path)


def configure(platform):
    source = LOCAL / "keys.json"
    try:
        local = json.loads(source.read_text()) if source.exists() else {}
    except ValueError:
        raise SystemExit("Invalid JSON in .dogality/keys.json")
    if not isinstance(local, dict):
        raise SystemExit("Expected an object in .dogality/keys.json")

    firebase = f"FIREBASE_{platform.upper()}_API_KEY"
    required = {firebase: "AIza"}
    if platform in NATIVE:
        required[f"REVENUECAT_{platform.upper()}_API_KEY"] = (
            "appl_" if platform == "ios" else "goog_"
        )
    defines = {}
    for name, prefix in required.items():
        value = os.environ.get(name, local.get(name))
        if not isinstance(value, str) or not re.fullmatch(prefix + r"[\w-]{10,}", value, re.ASCII):
            raise SystemExit(f"Missing or invalid {name} (expected {prefix}... SDK key)")
        defines[name] = value

    LOCAL.mkdir(mode=0o700, exist_ok=True)
    if platform in NATIVE:
        target = ROOT / NATIVE[platform]
        template = ROOT / "tool/config" / (target.name + ".template")
        content = template.read_text()
        if content.count("__FIREBASE_API_KEY__") != 1:
            raise SystemExit(f"Invalid template: {template.name}")
        write_private(target, content.replace("__FIREBASE_API_KEY__", defines[firebase]))
    write_private(LOCAL / f"{platform}.json", json.dumps(defines) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("platform", choices=["android", "ios", "web"])
    configure(parser.parse_args().platform)
