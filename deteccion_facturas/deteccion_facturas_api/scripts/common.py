from PIL import Image
from io import BytesIO

def fix_image_rotation(image):
    exif = image._getexif()
    if exif:
        orientation = exif.get(0x0112)
        if orientation == 3:
            image = image.rotate(180, expand=True)
        elif orientation == 6:
            image = image.rotate(270, expand=True)
        elif orientation == 8:
            image = image.rotate(90, expand=True)
    return image

def process_request(request):
    sent_image = request.files['image']
    image_data = sent_image.read()
    image = Image.open(BytesIO(image_data))
    image = fix_image_rotation(image)
    return image