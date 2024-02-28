import os

carpeta = 'C:/Users/Hiro/Documents/Trabajos/8vo Semestre/Desarrollo de Aplicaciones Inteligentes/dataset/facturas/f_handwritten/photo'
archivos = os.listdir(carpeta)
archivos.sort()
contador = 1

for archivo in archivos:
    nombre, extension = os.path.splitext(archivo)
    nuevo_nombre = f"PH-{contador:03d}{extension}"
    ruta_original = os.path.join(carpeta, archivo)
    ruta_nuevo = os.path.join(carpeta, nuevo_nombre)
    os.rename(ruta_original, ruta_nuevo)
    contador += 1