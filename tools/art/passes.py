"""python3 tools/art/passes.py <folder with icons/>

Cuts the pass pictures (assets/passes, numbered like Catalog.Passes) into round icons for the store: p_<key>.png and p_<key>@small.png.
"""
import glob, re, sys
from PIL import Image, ImageDraw

source = open('src/shared/Catalog.luau').read()
source = source[source.index('Catalog.Passes = {'):source.index('Catalog.Products = {')]
keys = re.findall(r'\bkey = "(\w+)"', source)
files = sorted(glob.glob('assets/passes/*.png'))
if len(keys) != len(files):
    raise SystemExit(f'{len(keys)} passes but {len(files)} pictures')
mask = Image.new('L', (2048, 2048), 0)
ImageDraw.Draw(mask).ellipse((8, 8, 2039, 2039), fill=255)
for key, file in zip(keys, files):
    picture = Image.open(file).convert('RGBA')
    picture.putalpha(mask.resize(picture.size, Image.LANCZOS))
    for side, end in ((168, ''), (56, '@small')):
        picture.resize((side, side), Image.LANCZOS).save(f'{sys.argv[1]}/icons/p_{key}{end}.png')
