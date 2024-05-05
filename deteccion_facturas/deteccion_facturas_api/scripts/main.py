from flask import Flask, jsonify, request
from yolo import Yolo
from trocr import TrOCR
from layoutlm import LayoutLM
from bert import BERT
from common import process_request


yolo = Yolo()
ocr = TrOCR()
layoutlm = LayoutLM()
bert = BERT()

app = Flask(__name__)

@app.route('/', methods=['POST'])
def post_route():
    image = process_request(request)
    boxes, classes = yolo(image)
    text, isHandwritten = ocr(image, boxes, classes)
    predictions = layoutlm(image, boxes, text, isHandwritten)
    data = bert(text, predictions, boxes, isHandwritten)
    return jsonify(data)

if __name__ == "__main__":
    app.run(host='0.0.0.0', port=5000)



