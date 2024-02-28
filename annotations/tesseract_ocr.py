import os
import json
import pytesseract
from pathlib import Path
from uuid import uuid4
from PIL import Image, ImageOps

LEVELS = {
    'page_num': 1,
    'block_num': 2,
    'par_num': 3,
    'line_num': 4,
    'word_num': 5
}

def apply_ocr_filters(image):
    image = image.convert("L")
    image = ImageOps.autocontrast(image)
    image.show()
    return image

def create_image_url(filepath):
    filename = os.path.basename(filepath)
    return f'http://localhost:8080/facturas_img/{filename}'

def convert_to_ls(image, filename, tesseract_output, per_level):
    image_width, image_height = image.size
    per_level_idx = LEVELS[per_level]
    results = []
    all_scores = []
    for i, level_idx in enumerate(tesseract_output['level']):
        if level_idx == per_level_idx:
            bbox = {
                'x': 100 * tesseract_output['left'][i] / image_width,
                'y': 100 * tesseract_output['top'][i] / image_height,
                'width': 100 * tesseract_output['width'][i] / image_width,
                'height': 100 * tesseract_output['height'][i] / image_height,
                'rotation': 0
            }

            words, confidences = [], []
            for j, curr_id in enumerate(tesseract_output[per_level]):
                if curr_id != tesseract_output[per_level][i]:
                    continue
            
                word = tesseract_output['text'][j]
  
                confidence = tesseract_output['conf'][j]
                words.append(word)
                if confidence != '-1':
                    confidences.append(float(confidence / 100.))

            text = ' '.join(words).strip()
            if not text:
                continue
            region_id = str(uuid4())[:10]
            score = sum(confidences) / len(confidences) if confidences else 0
            bbox_result = {
                'id': region_id, 'from_name': 'bbox', 'to_name': 'image', 'type': 'rectangle',
                'value': bbox}
            if per_level == 'word_num':
                transcription_result = {
                    'id': region_id, 'from_name': 'transcription', 'to_name': 'image', 'type': 'textarea',
                    'value': dict(text=[tesseract_output['text'][i]], **bbox), 'score': score}
            else:
                transcription_result = {
                    'id': region_id, 'from_name': 'transcription', 'to_name': 'image', 'type': 'textarea',
                    'value': dict(text=[text], **bbox), 'score': score}
            default_label = {
                'id': region_id, 'from_name': 'label', 'to_name': 'image', 'type': 'labels',
                'value': dict(labels=['O'], **bbox)}
            if score > 0.5:
                results.extend([bbox_result, transcription_result, default_label])
                all_scores.append(score)

    return {
        'data': {
            'ocr': create_image_url(filename)
        },
        'predictions': [{
            'result': results,
            'score': sum(all_scores) / len(all_scores) if all_scores else 0
        }]
    }

tasks = []
# collect the receipt images from the image directory
for f in Path('facturas_img').glob('*.jpg'):
    with Image.open(f.absolute()).convert("L") as image:
        print(f'Processing {f}')
        filename = f.name
        image = apply_ocr_filters(image)
        custom_config = r'--oem 3 --psm 6' 
        tesseract_output = pytesseract.image_to_data(image, lang='spa', config=custom_config, output_type=pytesseract.Output.DICT)
        task = convert_to_ls(image, filename, tesseract_output, 'word_num')
        tasks.append(task)

# create a file to import into Label Studio
with open('kie_tasks.json', mode='w') as f:
    json.dump(tasks, f, indent=2)