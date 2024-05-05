from transformers import VisionEncoderDecoderModel
from transformers import TrOCRProcessor
import torch

class TrOCR:
    def __init__(self):
        self.ocr_processor = TrOCRProcessor.from_pretrained("microsoft/trocr-large-stage1")
        self.ocr = VisionEncoderDecoderModel.from_pretrained("microsoft/trocr-large-stage1").to('cuda')
        print('TrOCR-PRT loaded')
        self.icr_processor = TrOCRProcessor.from_pretrained("microsoft/trocr-large-handwritten")
        self.icr = VisionEncoderDecoderModel.from_pretrained("deteccion_facturas/deteccion_facturas_api/models/trocr_hw").to('cuda')
        print('TrOCR-HW loaded')

    def __call__(self, image, bboxes, classes):
        classes = [cls for cls in classes if int(cls) == 0 or int(cls) == 1]
        lines = self.cut_images(image, bboxes)
        texts = []
        hws = 0
        for i, (line, cls) in enumerate(zip(lines, classes)):
            if int(cls) == 1:
                pixel_values = self.ocr_processor(line, return_tensors="pt").pixel_values
                with torch.no_grad():
                    generated_ids = self.ocr.generate(pixel_values.to('cuda'))
                generated_text = self.ocr_processor.batch_decode(generated_ids, skip_special_tokens=True)[0]
            elif int(cls) == 0:
                hws += 1
                pixel_values = self.icr_processor(line, return_tensors="pt").pixel_values
                with torch.no_grad():
                    generated_ids = self.icr.generate(pixel_values.to('cuda'))
                generated_text = self.icr_processor.batch_decode(generated_ids, skip_special_tokens=True)[0]
            texts.append(generated_text)
            print(f'{i+1}/{len(lines)}')
            print(generated_text)
        isHandwritten = hws > 3
        return texts, isHandwritten
    
    def cut_images(self, image, bboxes):
        lines = []
        for bbox in bboxes:
            line =  image.crop((int(bbox[0]), int(bbox[1]), int(bbox[2]), int(bbox[3])))
            lines.append(line)
        return lines

        

