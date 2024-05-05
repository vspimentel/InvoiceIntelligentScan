import torch
from transformers import LayoutLMv3ForTokenClassification
from transformers import LayoutLMv3Processor

class LayoutLM:
    def __init__(self):
        self.kie_hw_processor = LayoutLMv3Processor.from_pretrained("deteccion_facturas/deteccion_facturas_api/models/layout_hw", apply_ocr=False)
        self.kie_hw = LayoutLMv3ForTokenClassification.from_pretrained("deteccion_facturas/deteccion_facturas_api/models/layout_hw")
        self.kie_pt_processor = LayoutLMv3Processor.from_pretrained("deteccion_facturas/deteccion_facturas_api/models/layout_pt", apply_ocr=False)
        self.kie_pt = LayoutLMv3ForTokenClassification.from_pretrained("deteccion_facturas/deteccion_facturas_api/models/layout_pt")
        print('KIE loaded')
       
    def __call__(self, image, bboxes, text, isHandwritten):
        kie_bboxes = self.bbox2lmbox(bboxes, image)
        labels = [1 for i in text]
        if isHandwritten:
            print('hw')
            encoding = self.kie_hw_processor(images=image, text=text, boxes=kie_bboxes, word_labels=labels, truncation=True, return_tensors="pt")
            with torch.no_grad():
                outputs = self.kie_hw(**encoding.to('cpu'))
            logits = outputs.logits
            predictions = logits.argmax(-1).squeeze().tolist()
            labels = encoding.labels.squeeze().tolist()
            true_predictions = [self.kie_hw.config.id2label[pred] for pred, label in zip(predictions, labels) if label != - 100]
        else:
            print('pt')
            encoding = self.kie_pt_processor(images=image, text=text, boxes=kie_bboxes, word_labels=labels, truncation=True, return_tensors="pt")
            with torch.no_grad():
                outputs = self.kie_pt(**encoding.to('cpu'))
                logits = outputs.logits
            predictions = logits.argmax(-1).squeeze().tolist()
            labels = encoding.labels.squeeze().tolist()
            true_predictions = [self.kie_pt.config.id2label[pred] for pred, label in zip(predictions, labels) if label != - 100]
        return true_predictions
    
    def bbox2lmbox(self, bboxes, image):
        bboxes = bboxes.to('cpu')
        image_w, image_h = image.size
        n_bboxes = []
        for bbox in bboxes:
            x1, y1, x2, y2 = bbox.tolist()
            n_x1 = int((x1 / image_w) * 1000)
            n_y1 = int((y1 / image_h) * 1000)
            n_x2 = int((x2 / image_w) * 1000)
            n_y2 = int((y2 / image_h) * 1000)
            n_bboxes.append([n_x1, n_y1, n_x2, n_y2])
        return n_bboxes

   

