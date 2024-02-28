from PIL import Image
import json
from uuid import uuid4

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

with open('aaa.json', 'r', encoding="utf-8") as f:
    annotations = json.load(f)
number = 3847
tasks = []
for i, annotation in enumerate(annotations):
    file_name = annotation['ocr'].split('/')[4]
    image = Image.open(f'facturas_img/{file_name}')
    image = fix_image_rotation(image)
    image_w, image_h = image.size
    for i, bbox in enumerate(annotation['label']):
        label = bbox['labels'][0]
        if label != 'O':
            x1 =  (bbox['x']/100) * image_w
            y1 =  (bbox['y']/100) * image_h
            w =  (bbox['width']/100) * image_w
            h =  (bbox['height']/100) * image_h
            x2 = x1 + w
            y2 = y1 + h
            cropped = image.crop((x1, y1, x2, y2))
            cropped.save(f'ocr_hw/{number:03d}.jpg')
            region_id = str(uuid4())[:10]
            text = annotation['transcription'][i]
            task = {
                'data' : {
                    "captioning" : f"http://localhost:8080/ocr_hw/{number:03d}.jpg"
                },
                "annotations" : [
                    {
                        "result": [{
                            "value" : {
                                "text" : [
                                    text
                                ]
                            },
                            "from_name": "caption",
                            "to_name": "image",
                            "type": "textarea",
                            "id" : region_id
                        }]
                    }
                ]
            }
            tasks.append(task)
            number += 1

with open("ocr_prt_annotations3.json", "w") as json_file:
    json.dump(tasks, json_file)

  