from transformers import AutoTokenizer
from transformers import AutoModelForTokenClassification
from transformers import pipeline

class BERT:
    def __init__(self):
        self.bert = pipeline("token-classification", model='deteccion_facturas/deteccion_facturas_api/models/bert', aggregation_strategy="simple")
        print('BERT loaded')

    def __call__(self, texts, predictions, boxes, isHandwritten):
        if(isHandwritten):
            texts, predictions = self.order_texts_hw(texts, boxes, predictions)
        else:
            texts, predictions = self.order_texts_pt(texts, boxes, predictions)
        data = ""
        for text, prediction in zip(texts, predictions):
            label = self.iob_to_label(prediction)
            if label != 'other':
                data = data + ' ' + text
        print(data)
        results = self.bert(data)
        data = {}
        for result in results:
            print(result)
        for result in results:
            entity = result['entity_group']
            word = result['word']
            if entity in data:
                if entity == "NAME" or entity == "DATE":
                    data[entity] = f"{data[entity]} {word}"
                else:   
                    data[entity] = f"{data[entity]}{word}"
            else:
                data[entity] = word
        return data

    def iob_to_label(self, label):
        label = label[2:]
        if not label:
            return 'other'
        return label
    
    def order_texts_pt(self, texts, boxes, predictions):
        boxes_texts = [(bbox[0], bbox[1], text, prediction) for bbox, text, prediction in zip(boxes, texts, predictions)]
        ordered = sorted(boxes_texts, key=lambda bbox: (bbox[1], bbox[0]))
        texts = [bbox_text[2] for bbox_text in ordered]
        predictions = [bbox_text[3] for bbox_text in ordered]
        return texts, predictions
    def order_texts_hw(self, texts, boxes, predictions):
        boxes_texts = [(bbox[0], bbox[3], text, prediction) for bbox, text, prediction in zip(boxes, texts, predictions)]
        ordered = sorted(boxes_texts, key=lambda bbox: (bbox[0], bbox[1]))
        texts = [bbox_text[2] for bbox_text in ordered]
        predictions = [bbox_text[3] for bbox_text in ordered]
        return texts, predictions