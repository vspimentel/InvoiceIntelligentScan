import cv2
import albumentations as A
import random as r
import os

image_root = 'images'
labels_root = 'labels'
a_images = 'a_images'
a_labels = 'a_labels'
files = os.listdir(image_root)
files = [file.split('.')[0] for file in files]
#files = [files[0].split('.')[0]]

for i, file in enumerate(files):
    image = cv2.imread(f'{image_root}/{file}.jpg')
    
    with open(f'{labels_root}/{file}.txt', 'r') as f:
        data = f.readlines()

    bbox_list = []
    labels_list = []
    for line in data:
        line = line.split(' ')
        xc = float(line[1]) if float(line[1]) <= 1 else float(1) 
        yc = float(line[2]) if float(line[2]) <= 1 else float(1)
        w = float(line[3]) if float(line[3]) <= 1 else float(1)
        h = float(line[4]) if float(line[4]) <= 1 else float(1)
        label = int(line[0]) 
        bbox_list.append([xc, yc, w, h])
        labels_list.append(label)

    cv2.imwrite(f'{a_images}/{file}.jpg', image)
    with open(f'{a_labels}/{file}.txt', 'w') as f:
        for bbox, label in zip(bbox_list, labels_list):
            f.write(f'{label} {bbox[0]} {bbox[1]} {bbox[2]} {bbox[3]}\n')

    transform = A.Compose(
        [A.GaussianBlur(blur_limit=(5, 11), p=1)], 
        bbox_params = A.BboxParams(format='yolo', label_fields=['labels'])
    )

    augmented = transform(image=image, bboxes=bbox_list, labels=labels_list)

    t_image = augmented['image']
    cv2.imwrite(f'{a_images}/{file}-B.jpg', t_image)

    t_bboxes = augmented['bboxes']
    t_labels = augmented['labels']

    with open(f'{a_labels}/{file}-B.txt', 'w') as f:
        for bbox, label in zip(t_bboxes, t_labels):
            f.write(f'{label} {bbox[0]} {bbox[1]} {bbox[2]} {bbox[3]}\n')

    transform = A.Compose(
        [A.Defocus(p=1)], 
        bbox_params = A.BboxParams(format='yolo', label_fields=['labels'])
    )

    augmented = transform(image=image, bboxes=bbox_list, labels=labels_list)

    t_image = augmented['image']
    cv2.imwrite(f'{a_images}/{file}-DF.jpg', t_image)

    t_bboxes = augmented['bboxes']
    t_labels = augmented['labels']

    with open(f'{a_labels}/{file}-DF.txt', 'w') as f:
        for bbox, label in zip(t_bboxes, t_labels):
            f.write(f'{label} {bbox[0]} {bbox[1]} {bbox[2]} {bbox[3]}\n')
        
    transform = A.Compose(
        [A.RandomRain(p=1)], 
        bbox_params = A.BboxParams(format='yolo', label_fields=['labels'])
    )

    augmented = transform(image=image, bboxes=bbox_list, labels=labels_list)

    t_image = augmented['image']
    cv2.imwrite(f'{a_images}/{file}-RA.jpg', t_image)

    t_bboxes = augmented['bboxes']
    t_labels = augmented['labels']

    with open(f'{a_labels}/{file}-RA.txt', 'w') as f:
        for bbox, label in zip(t_bboxes, t_labels):
            f.write(f'{label} {bbox[0]} {bbox[1]} {bbox[2]} {bbox[3]}\n')

    transform = A.Compose(
        [A.Sharpen(p=1)], 
        bbox_params = A.BboxParams(format='yolo', label_fields=['labels'])
    )

    augmented = transform(image=image, bboxes=bbox_list, labels=labels_list)

    t_image = augmented['image']
    cv2.imwrite(f'{a_images}/{file}-S.jpg', t_image)

    t_bboxes = augmented['bboxes']
    t_labels = augmented['labels']

    with open(f'{a_labels}/{file}-S.txt', 'w') as f:
        for bbox, label in zip(t_bboxes, t_labels):
            f.write(f'{label} {bbox[0]} {bbox[1]} {bbox[2]} {bbox[3]}\n')

    transform = A.Compose(
        [A.ColorJitter(p=1)], 
        bbox_params = A.BboxParams(format='yolo', label_fields=['labels'])
    )

    augmented = transform(image=image, bboxes=bbox_list, labels=labels_list)

    t_image = augmented['image']
    cv2.imwrite(f'{a_images}/{file}-J.jpg', t_image)

    t_bboxes = augmented['bboxes']
    t_labels = augmented['labels']

    with open(f'{a_labels}/{file}-J.txt', 'w') as f:
        for bbox, label in zip(t_bboxes, t_labels):
            f.write(f'{label} {bbox[0]} {bbox[1]} {bbox[2]} {bbox[3]}\n')

    transform = A.Compose(
        [A.MotionBlur(blur_limit=(5, 11), p=1)], 
        bbox_params = A.BboxParams(format='yolo', label_fields=['labels'])
    )

    augmented = transform(image=image, bboxes=bbox_list, labels=labels_list)

    t_image = augmented['image']
    cv2.imwrite(f'{a_images}/{file}-M.jpg', t_image)

    t_bboxes = augmented['bboxes']
    t_labels = augmented['labels']

    with open(f'{a_labels}/{file}-M.txt', 'w') as f:
        for bbox, label in zip(t_bboxes, t_labels):
            f.write(f'{label} {bbox[0]} {bbox[1]} {bbox[2]} {bbox[3]}\n')
    
    angle = r.randint(-25, 25)
    transform = A.Compose(
        [A.Rotate(limit = angle, border_mode=cv2.BORDER_CONSTANT)], 
        bbox_params = A.BboxParams(format='yolo', label_fields=['labels'])
    )

    augmented = transform(image=image, bboxes=bbox_list, labels=labels_list)

    t_image = augmented['image']
    cv2.imwrite(f'{a_images}/{file}-R.jpg', t_image)

    t_bboxes = augmented['bboxes']
    t_labels = augmented['labels']

    with open(f'{a_labels}/{file}-R.txt', 'w') as f:
        for bbox, label in zip(t_bboxes, t_labels):
            f.write(f'{label} {bbox[0]} {bbox[1]} {bbox[2]} {bbox[3]}\n')

    transform = A.Compose(
        [A.HorizontalFlip(p=1)], 
        bbox_params = A.BboxParams(format='yolo', label_fields=['labels'])
    )

    augmented = transform(image=image, bboxes=bbox_list, labels=labels_list)

    t_image = augmented['image']
    cv2.imwrite(f'{a_images}/{file}-H.jpg', t_image)

    t_bboxes = augmented['bboxes']
    t_labels = augmented['labels']

    with open(f'{a_labels}/{file}-H.txt', 'w') as f:
        for bbox, label in zip(t_bboxes, t_labels):
            f.write(f'{label} {bbox[0]} {bbox[1]} {bbox[2]} {bbox[3]}\n')
    
    print(f'Images processed: {i+1}/{len(files)}')
