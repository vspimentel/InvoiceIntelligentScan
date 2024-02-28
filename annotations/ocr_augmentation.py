from straug.warp import Distort
from straug.geometry import Perspective, Rotate
from straug.blur import DefocusBlur, MotionBlur
from straug.weather import Snow, Shadow
from straug.camera import Contrast, JpegCompression

def apply_augmentation(img, name, text, annotations):
    aug_img = Perspective()(img)
    aug_img.save(f"icr/{name}-P.jpg")
    annotations[f'{name}-P.jpg'] = text

    aug_img = Distort()(img)
    aug_img.save(f"icr/{name}-D.jpg")
    annotations[f'{name}-D.jpg'] = text

    aug_img = DefocusBlur()(img)
    aug_img.save(f"icr/{name}-DB.jpg")
    annotations[f'{name}-DB.jpg'] = text

    aug_img = Snow()(img)
    aug_img.save(f"icr/{name}-N.jpg")
    annotations[f'{name}-N.jpg'] = text

    aug_img = Contrast()(img)
    aug_img.save(f"icr/{name}-C.jpg")
    annotations[f'{name}-C.jpg'] = text