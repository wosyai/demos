"""Build a lossless transport for the packed Apollo material atlas."""
import io
from PIL import Image


def bake(original):
    with Image.open(io.BytesIO(original)) as im:
        rgba = im.convert('RGBA')
    if rgba.size != (1024, 512):
        raise ValueError('Unexpected Apollo material atlas dimensions')
    output = io.BytesIO()
    rgba.save(output, 'WEBP', lossless=True, quality=100, method=6, exact=True)
    result = output.getvalue()
    with Image.open(io.BytesIO(result)) as im:
        if im.convert('RGBA').tobytes() != rgba.tobytes():
            raise ValueError('Packed Apollo material channels must remain byte-exact')
    return result
