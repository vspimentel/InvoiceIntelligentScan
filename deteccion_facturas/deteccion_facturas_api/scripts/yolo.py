from ultralytics import YOLO
from PIL import ImageDraw
from common import fix_image_rotation

class Yolo:
    def __init__(self):
        self.yolo = YOLO('deteccion_facturas_api/models/yolo.pt')
        print('Yolo loaded')
        
    def __call__(self, image):
        results = self.yolo(image, conf = 0.1, iou = 0.5)
        bboxes = results[0].boxes.xyxy
        classes = results[0].boxes.cls
        return bboxes, classes
    
    def draw_rects(self, image, boxes):
        for box in boxes:
            draw = ImageDraw.Draw(image)
            box = box.tolist()
            draw.rectangle(box, outline = 'red')
        image.show()



