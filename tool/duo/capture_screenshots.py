#!/usr/bin/env python3
"""Capture the running debug entrypoint on the actual Duo simulator.

Select Closed in Device Hub and run outer. Select Open and run inner
--orientation portrait; then rotate the device and run inner --orientation landscape.
No device frame, scaling, generated UI, or screenshot composition is applied.
"""
import argparse
import json
import subprocess
import time
import urllib.parse
import urllib.request
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument('display', choices=['outer', 'inner'])
parser.add_argument('--device', required=True)
parser.add_argument('--orientation', choices=['portrait', 'landscape', 'all'], default='all')
parser.add_argument('--output', default='build/duo-release/screenshots')
args = parser.parse_args()
scenes = [('01-home', 'home', False), ('02-quiz', 'quiz', False)] if args.display == 'outer' else [('03-explore', 'explore', False), ('04-details', 'details', False), ('05-comparison', 'comparison', True), ('06-my-dogs', 'dogs', True)]
scenes = [scene for scene in scenes if args.orientation == 'all' or scene[2] == (args.orientation == 'landscape')]
expected = (1398, 2034) if args.display == 'outer' else (2007, 2853)
manifest_path = Path(args.output).parent / ('captures-' + args.display + '-' + args.orientation + '.json')
manifest = []
for locale in ['pl', 'en', 'de', 'es', 'fr']:
    directory = Path(args.output) / locale
    directory.mkdir(parents=True, exist_ok=True)
    for name, scene, landscape in scenes:
        query = urllib.parse.urlencode({'screen': scene, 'locale': locale, 'landscape': str(landscape).lower()})
        with urllib.request.urlopen('http://127.0.0.1:8127/scene?' + query, timeout=20) as response:
            json.load(response)
        # Allow orientation, fonts, and remote breed thumbnails to settle.
        time.sleep(3)
        with urllib.request.urlopen('http://127.0.0.1:8127/status', timeout=10) as response:
            status = json.load(response)
        actual = (int(status['physicalWidth']), int(status['physicalHeight']))
        target = expected[::-1] if landscape else expected
        if status['errors'] or actual != target:
            raise RuntimeError(f'{locale}/{scene}: expected {target}; {status}')
        path = directory / (name + '-' + args.display + '.png')
        subprocess.run(['xcrun', 'simctl', 'io', args.device, 'screenshot', '--display=' + ('1' if args.display == 'outer' else '3'), str(path)], check=True)
        manifest.append({'path': str(path), 'locale': locale, 'scene': scene, 'display': args.display, 'landscape': landscape, 'runtime': 'iOS 27.1', 'device': args.device, 'status': status})
        print(path, flush=True)
manifest_path.write_text(json.dumps(manifest, indent=2) + '\n')
