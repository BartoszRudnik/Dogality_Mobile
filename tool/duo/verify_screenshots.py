#!/usr/bin/env python3
"""Validate, remove only the unused opaque alpha channel, and make QA sheets.
Run with the bundled workspace Python (Pillow).
"""
import hashlib
import json
from pathlib import Path
from PIL import Image, ImageDraw

root = Path('build/duo-release')
results = []
allowed = {(1398, 2034), (2034, 1398), (2007, 2853), (2853, 2007)}
for locale in ['pl', 'en', 'de', 'es', 'fr']:
    paths = sorted((root / 'screenshots' / locale).glob('*.png'))
    if len(paths) != 6:
        raise SystemExit(f'{locale}: expected six images, got {len(paths)}')
    sheet = Image.new('RGB', (1800, 1120), '#e5e7eb')
    draw = ImageDraw.Draw(sheet)
    for index, path in enumerate(paths):
        with Image.open(path) as source:
            source.load()
            if source.size not in allowed:
                raise SystemExit(f'Invalid dimensions: {path}: {source.size}')
            if source.mode == 'RGBA' and source.getchannel('A').getextrema() != (255, 255):
                raise SystemExit(f'Unexpected transparency: {path}')
            image = source.convert('RGB')
        # Exact native dimensions and pixels; only remove an opaque alpha channel.
        image.save(path)
        results.append({'path': str(path), 'width': image.width, 'height': image.height, 'mode': image.mode, 'sha256': hashlib.sha256(path.read_bytes()).hexdigest()})
        image.thumbnail((560, 500))
        x, y = (index % 3) * 600, (index // 3) * 560
        sheet.paste(image, (x + (600 - image.width) // 2, y + 30))
        draw.text((x + 12, y + 8), f'{locale} | {path.name}', fill='black')
    qa = root / 'visual-qa'
    qa.mkdir(exist_ok=True)
    sheet.save(qa / (locale + '.jpg'), quality=90)
(root / 'screenshots-verification.json').write_text(json.dumps(results, indent=2) + '\n')
print(f'Validated {len(results)} native-size RGB screenshots.')
