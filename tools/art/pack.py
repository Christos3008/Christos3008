"""python3 tools/art/pack.py <folder with icons/ and frames/> <out folder>

Puts all pictures on as few sheets as possible, with at most 256 colours each, ready for pack.luau.
Needs: pip install pillow imagequant numpy
"""
import json, os, struct, sys
import imagequant, numpy as np
from PIL import Image, ImageFilter

SIDE, GAP = 1024, 2
src, out = sys.argv[1:3]
slices = json.load(open(f'{src}/frames/slices.json'))
items = []
for folder in ('icons', 'frames'):
    for file in sorted(os.listdir(f'{src}/{folder}')):
        if file.endswith('.png'):
            name = file[:-4]
            items.append(dict(name=('i/' if folder == 'icons' else '') + name, image=Image.open(f'{src}/{folder}/{file}').convert('RGBA'), **(slices.get(name) or {}) if folder == 'frames' else {}))

def colours(image):
    """palette and indices; see-through pixels take the colour of their surroundings, or edges would turn dark"""
    a = np.array(image)
    if a[..., 3].max() == 0:
        raise SystemExit('empty picture')
    solid = a[a[..., 3] > 0]
    pale = solid[..., :3].min() > 250
    q = imagequant.quantize_pil_image(image, dithering_level=0.0 if pale else 0.8, max_colors=256, min_quality=0, max_quality=100)
    index = np.array(q)
    p = np.array(q.getpalette('RGBA'), dtype=np.uint8).reshape(-1, 4)
    used = int(index.max()) + 1
    p = p[:used].copy()
    if pale:
        p[:, :3] = 255
    else:
        rim = a[(a[..., 3] > 0) & (a[..., 3] < 120)]
        near = rim[:, :3].mean(0) if len(rim) else solid[:, :3].mean(0)
        p[p[:, 3] == 0, :3] = near
    return p, index.astype(np.uint8)

# shelves, tallest first
sheets, entries = [], {}
def place(w, h, alone):
    if alone:
        sheets.append(dict(alone=True, w=w, h=h, parts=[]))
        return len(sheets) - 1, 0, 0
    for i, s in enumerate(sheets):
        if s.get('alone'):
            continue
        for shelf in s['shelves']:
            if shelf[1] >= h and shelf[1] - h < 40 and shelf[2] + w + GAP <= SIDE:
                x = shelf[2]; shelf[2] += w + GAP
                return i, x, shelf[0]
        top = s['top']
        if top + h + GAP <= SIDE:
            s['shelves'].append([top, h, w + GAP]); s['top'] = top + h + GAP
            return i, 0, top
    sheets.append(dict(w=SIDE, h=SIDE, shelves=[[0, h, w + GAP]], top=h + GAP, parts=[]))
    return len(sheets) - 1, 0, 0

for item in sorted(items, key=lambda e: (-e['image'].size[1], -e['image'].size[0], e['name'])):
    w, h = item['image'].size
    sheet, x, y = place(w, h, item.get('alone'))
    palette, index = colours(item['image'])
    sheets[sheet]['parts'].append((x, y, w, h, palette, index))
    entries[item['name']] = [sheet + 1, x, y, w, h] + (item.get('slice') or [])

os.makedirs(out, exist_ok=True)
for i, s in enumerate(sheets, 1):
    used = max(y + h for x, y, w, h, *_ in s['parts'])
    s['h'] = s['h'] if s.get('alone') else min(SIDE, -(-used // 4) * 4)
    data = struct.pack('<HHH', s['w'], s['h'], len(s['parts']))
    preview = np.zeros((s['h'], s['w'], 4), dtype=np.uint8)
    for x, y, w, h, palette, index in s['parts']:
        data += struct.pack('<HHHHH', x, y, w, h, len(palette)) + palette.tobytes() + index.tobytes()
        preview[y:y + h, x:x + w] = palette[index]
    Image.fromarray(preview).save(f'{out}/sheet{i}.png')
    open(f'{out}/sheet{i}.bin', 'wb').write(data)
    print(f'sheet {i}: {s["w"]}x{s["h"]}, {len(s["parts"])} pictures, {len(data) // 1024} KB')
json.dump(dict(sheets=len(sheets), pictures=entries), open(f'{out}/index.json', 'w'), separators=(',', ':'))
print(len(entries), 'pictures')
