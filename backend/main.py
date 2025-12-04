import asyncio
import io
import os
import shutil

import numpy as np
import uvicorn
from fastapi import FastAPI, File, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image

# Intentar importar tensorflow para predicción real
try:
    import tensorflow as tf
    MODEL_PATH = "potato_model.h5"
    if os.path.exists(MODEL_PATH):
        print(f"✅ Cargando modelo real desde {MODEL_PATH}...")
        model = tf.keras.models.load_model(MODEL_PATH)
        # Definir las clases manualmente o cargarlas.
        # Orden alfabético por defecto de ImageDataGenerator para Potato:
        CLASS_NAMES = ['Potato___Early_blight',
                       'Potato___Late_blight', 'Potato___healthy']
        USE_MOCK = False
    else:
        print("⚠️ Modelo no encontrado. Usando modo SIMULACIÓN.")
        USE_MOCK = True
except ImportError:
    print("⚠️ TensorFlow no instalado. Usando modo SIMULACIÓN.")
    USE_MOCK = True
except Exception as e:
    print(f"⚠️ Error cargando modelo: {e}. Usando modo SIMULACIÓN.")
    USE_MOCK = True

app = FastAPI()

# Variable global para controlar la secuencia de demostración
mock_counter = 0

# Configure CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
def readRoot():
    mode = "SIMULACIÓN" if USE_MOCK else "IA REAL (PAPA)"
    return {"message": f"Golden Berry Disease Detection API is Running! Mode: {mode}"}


def prepare_image(image_bytes):
    img = Image.open(io.BytesIO(image_bytes))
    img = img.resize((224, 224))  # Tamaño que espera MobileNetV2
    img = img.convert('RGB')
    img_array = np.array(img)
    img_array = np.expand_dims(img_array, axis=0)  # Crear batch de 1
    img_array = img_array / 255.0  # Normalizar
    return img_array


@app.post("/predict")
async def predictDisease(file: UploadFile = File(...)):
    # Leer archivo
    contents = await file.read()

    if not USE_MOCK:
        try:
            # Predicción REAL
            processed_image = prepare_image(contents)
            predictions = model.predict(processed_image)
            predicted_class_index = np.argmax(predictions[0])
            confidence = float(np.max(predictions[0]))

            result_raw = CLASS_NAMES[predicted_class_index]

            # Formatear resultado para el usuario
            if result_raw == 'Potato___healthy':
                result = "Healthy Golden Berry (Potato Model)"
            elif result_raw == 'Potato___Early_blight':
                result = "Diseased: Early Blight (Tizón Temprano)"
            elif result_raw == 'Potato___Late_blight':
                result = "Diseased: Late Blight (Tizón Tardío)"
            else:
                result = f"Diseased: {result_raw}"

            return {
                "filename": file.filename,
                "prediction": result,
                "confidence": f"{confidence:.2f}",
                "mode": "Real AI"
            }

        except Exception as e:
            print(f"Error en predicción: {e}")
            # Fallback a mock si falla algo interno
            pass

    # Mock Prediction Logic (Fallback)
    # Simular tiempo de procesamiento (3 segundos) para dar emoción
    await asyncio.sleep(3)

    global mock_counter

    # Secuencia solicitada: Sana -> Tizón -> No hay planta
    outcomes = [
        "Healthy Plant (Sana)",
        "Diseased: Late Blight (Tizón Tardío)",
        "Invalid Image: Not a Leaf"
    ]

    # Seleccionar resultado basado en el contador
    result = outcomes[mock_counter % len(outcomes)]
    mock_counter += 1

    return {"filename": file.filename, "prediction": result, "mode": "Simulation (Demo Sequence)"}

if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
