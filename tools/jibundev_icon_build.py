import io
import sys

from PIL import Image

SIZES = [16, 24, 32, 48, 64, 128, 256]

data = sys.stdin.buffer.read()
if not data:
    print("jibundev_icon_build: stdin is empty", file=sys.stderr)
    sys.exit(1)
src = Image.open(io.BytesIO(data)).convert("RGBA")
side = max(src.size)
square = Image.new("RGBA", (side, side), (0, 0, 0, 0))
square.paste(src, ((side - src.width) // 2, (side - src.height) // 2))
out = io.BytesIO()
square.resize((256, 256), Image.LANCZOS).save(out, format="ICO", sizes=[(s, s) for s in SIZES])
sys.stdout.buffer.write(out.getvalue())
print(f"jibundev_icon_build: {src.width}x{src.height} -> ico {SIZES}", file=sys.stderr)
