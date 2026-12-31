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


def sdk_key(name, value, prefix):
    if value is None:
        raise ValueError(f"{name} is missing from the environment and .dogality/keys.json")
    if not isinstance(value, str):
        raise ValueError(f"{name} must be a string")
    # Accept a raw value, quoted value, or the matching line copied from JSON/.env.
    value = value.strip()
    assignment = re.fullmatch(rf'(?:"{name}"|{name})\s*[:=]\s*(.*)', value)
    if assignment:
        value = assignment[1].rstrip(",").strip()
    if value.startswith('"') and value.endswith('",'):
        value = value[:-1]
    if len(value) >= 2 and value[0] in "'\"`" and value[0] == value[-1]:
        value = value[1:-1].strip()
    if not value:
        raise ValueError(f"{name} is empty")
    if not re.fullmatch(prefix + r"[\w-]{10,}", value, re.ASCII):
        raise ValueError(f"{name} has invalid format (expected {prefix}... SDK key)")
    return value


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
    errors = []
    for name, prefix in required.items():
        try:
            defines[name] = sdk_key(name, os.environ.get(name, local.get(name)), prefix)
        except ValueError as error:
            errors.append(str(error))
    if errors:
        raise SystemExit("\n".join(errors))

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
