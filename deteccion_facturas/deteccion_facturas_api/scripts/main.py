from flask import Flask, jsonify, request
from yolo import Yolo
from trocr import TrOCR
from layoutlm import LayoutLM
from bert import BERT
from common import procces_request


yolo = Yolo()
ocr = TrOCR()
layoutlm = LayoutLM()
bert = BERT()

app = Flask(__name__)

@app.route('/', methods=['POST'])
def post_route():
    image = procces_request(request)
    boxes, classes = yolo(image)
    text, isHadwritten = ocr(image, boxes, classes)
    predictions = layoutlm(image, boxes, text, isHadwritten)
    data = bert(text, predictions, boxes, isHadwritten)
    return jsonify(data)

if __name__ == "__main__":
    app.run(host='0.0.0.0', port=5000)



