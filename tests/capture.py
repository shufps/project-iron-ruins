from PIL import Image
from pathlib import Path
for p in Path("build").glob('*.gd'):
    Image.frombytes('RGB',(256,240),p.read_bytes()[11:],"raw","XRGB").save(f'screenshots/{p.stem}.png')
    p.unlink()
