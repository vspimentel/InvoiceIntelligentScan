import json
from PIL import Image
from ocr_augmentation import apply_augmentation

with open('aaa.json', 'r', encoding="utf-8") as f:
    annotations = json.load(f)

ocr_annotations = {}
number = 9207
for i, annotation in enumerate(annotations):
    if 'caption' in annotation:
        file_name = annotation['captioning'].split('/')[4]
        text = annotation['caption']
        ocr_annotations[f"{number:04d}.jpg"] = text
        image = Image.open(f'ocr_hw/{file_name}')
        image.save(f"icr/{number:04d}.jpg")
        apply_augmentation(image, f"{number:04d}.jpg", text, ocr_annotations)
        print(f"{i+1}/{len(annotations)}")
        number += 1

with open('icr_anns.json', "w", encoding="utf-8") as f:
    json.dump(ocr_annotations, f, ensure_ascii=False, indent=4)