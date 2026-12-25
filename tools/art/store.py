"""python3 tools/art/store.py <folder with icons/>

Cuts the pictures of the store (assets/store, numbered like the lists in Catalog.luau) into round icons for the game: p_<key>.png and
p_<key>@small.png. Pets are shown as real models in the game and looks have a window of their own, so those are left out.
"""
import glob, re, sys
from PIL import Image, ImageDraw

source = open('src/shared/Catalog.luau').read()
start, end = source.index('Catalog.Products = {'), source.index('Catalog.Club = {')
mask = Image.new('L', (2048, 2048), 0)
ImageDraw.Draw(mask).ellipse((8, 8, 2039, 2039), fill=255)
for folder, part in (('passes', source[:start]), ('products', source[start:end])):
    items = re.split(r'(?=\bkey = ")', part)[1:]
    files = sorted(glob.glob(f'assets/store/{folder}/*'))
    if len(items) != len(files):
        raise SystemExit(f'{len(items)} {folder} but {len(files)} pictures')
    for item, file in zip(items, files):
        if re.search(r'section = "(Pets|Style)"', item):
            continue
        key = re.match(r'key = "(\w+)"', item).group(1)
        picture = Image.open(file).convert('RGBA')
        picture.putalpha(mask.resize(picture.size, Image.LANCZOS))
        for side, tail in ((168, ''), (56, '@small')):
            picture.resize((side, side), Image.LANCZOS).save(f'{sys.argv[1]}/icons/p_{key}{tail}.png')
