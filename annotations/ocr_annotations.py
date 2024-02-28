from PIL import Image
import json
from ocr_augmentation import apply_augmentation

with open('icr3.json', 'r', encoding="utf-8") as f:
    annotations = json.load(f)
number = 6449
ocr_annotations = {}

for j, annotation in enumerate(annotations):
    file_name = annotation['ocr'].split('/')[4]
    image = Image.open(f'pages/{file_name}')
    for i, bbox in enumerate(annotation['bbox']):
        image_w = bbox['original_width']
        image_h = bbox['original_height']
        x1 =  (bbox['x']/100) * image_w
        y1 =  (bbox['y']/100) * image_h
        w =  (bbox['width']/100) * image_w
        h =  (bbox['height']/100) * image_h
        x2 = x1 + w
        y2 = y1 + h
        cropped = image.crop((x1, y1, x2, y2))
        cropped.save(f'icr/{number:03d}.jpg')
        text = annotation['transcription'][i]
        ocr_annotations[f'{number:03d}.jpg'] = text
        apply_augmentation(cropped, f'{number:03d}', text, ocr_annotations)
        number += 1
        print(f"Page {j+1}/{len(annotations)}; Text {i+1}/{len(annotation['bbox'])}")

with open('ocr_annotations3.json', "w", encoding="utf-8") as f:
    json.dump(ocr_annotations, f, ensure_ascii=False, indent=4)
