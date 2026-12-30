#!/usr/bin/env python3
"""Verify the built artifact, not just Xcode project settings."""
import argparse
import hashlib
import json
import plistlib
import subprocess
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--archive', type=Path, default=Path('build/ios/archive/Runner.xcarchive'))
parser.add_argument('--expected-version', default='1.17.0')
parser.add_argument('--require-distribution', action='store_true')
parser.add_argument('--output', type=Path, default=Path('build/duo-release/archive-verification.json'))
args = parser.parse_args()
archive = args.archive
app = archive / 'Products/Applications/Runner.app'
with (app / 'Info.plist').open('rb') as file:
    info = plistlib.load(file)
verification = subprocess.run(['codesign', '--verify', '--deep', '--strict', str(app)], capture_output=True, text=True)
identity = subprocess.run(['codesign', '-dv', '--verbose=2', str(app)], capture_output=True, text=True)
fields = ['CFBundleIdentifier', 'CFBundleShortVersionString', 'CFBundleVersion', 'MinimumOSVersion', 'DTSDKName', 'DTXcodeBuild', 'UIDeviceFamily', 'UISupportedInterfaceOrientations']
result = {field: info.get(field) for field in fields}
result['codeSignatureValid'] = verification.returncode == 0
result['signingAuthorities'] = [line.removeprefix('Authority=') for line in identity.stderr.splitlines() if line.startswith('Authority=')]
result['distributionExportAvailable'] = bool(list(Path('build/ios/ipa').glob('*.ipa')))
# Exact capture-only sentinel must not occur in production AOT code.
framework = app / 'Frameworks/App.framework/App'
result['captureEntrypointSentinelAbsent'] = b'Capture entrypoint is debug-only' not in framework.read_bytes()
source = hashlib.sha256()
paths = sorted([*Path('lib').rglob('*.dart'), Path('ios/Runner/AppDelegate.swift'), Path('ios/Runner/Info.plist'), Path('pubspec.yaml'), Path('pubspec.lock')])
for path in paths:
    source.update(str(path).encode())
    source.update(path.read_bytes())
result['currentSourceSha256'] = source.hexdigest()
result['sourceFingerprintMeaning'] = 'Current checkout only; compare the Cloud archive commit separately.'
result['aotNewerThanDartSources'] = framework.stat().st_mtime >= max(path.stat().st_mtime for path in Path('lib').rglob('*.dart'))
result['runnerNewerThanAppDelegate'] = (app / 'Runner').stat().st_mtime >= Path('ios/Runner/AppDelegate.swift').stat().st_mtime
result['gitBase'] = subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip()
result['archivePath'] = str(archive.resolve())
result['physicalDuoVerified'] = False
result['appStoreStateVerified'] = False
result['distributionSignature'] = any(authority.startswith('Apple Distribution:') for authority in result['signingAuthorities'])
output = args.output
output.parent.mkdir(parents=True, exist_ok=True)
output.write_text(json.dumps(result, indent=2) + '\n')
assert result['codeSignatureValid'], verification.stderr
assert result['CFBundleShortVersionString'] == args.expected_version
sdk_version = tuple(int(part) for part in result['DTSDKName'].removeprefix('iphoneos').split('.'))
assert sdk_version >= (27, 1)
if args.require_distribution:
    assert result['distributionSignature'], 'Expected an Apple Distribution signature'
assert result['MinimumOSVersion'] == '15.6'
assert result['UIDeviceFamily'] == [1]
assert set(result['UISupportedInterfaceOrientations']) == {'UIInterfaceOrientationPortrait', 'UIInterfaceOrientationLandscapeLeft', 'UIInterfaceOrientationLandscapeRight'}
assert result['captureEntrypointSentinelAbsent']
assert result['aotNewerThanDartSources']
assert result['runnerNewerThanAppDelegate']
print(json.dumps(result, indent=2))
