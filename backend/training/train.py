import os

import tensorflow as tf
from tensorflow.keras.applications import MobileNetV2
from tensorflow.keras.layers import Dense, Dropout, GlobalAveragePooling2D
from tensorflow.keras.models import Model
from tensorflow.keras.optimizers import Adam
from tensorflow.keras.preprocessing.image import ImageDataGenerator

# --- CONFIGURACIÓN ---
# Ruta donde descomprimirás el dataset de Kaggle
DATASET_DIR = "../dataset/PlantVillage"
IMG_SIZE = (224, 224)
BATCH_SIZE = 32
EPOCHS = 10
LEARNING_RATE = 0.0001


def train_model():
    print(f"🔍 Buscando dataset en: {os.path.abspath(DATASET_DIR)}")

    if not os.path.exists(DATASET_DIR):
        print("❌ ERROR: No se encontró la carpeta del dataset.")
        print("1. Descarga el dataset de Kaggle: https://www.kaggle.com/datasets/arjuntejaswi/plant-village")
        print("2. Descomprímelo dentro de la carpeta 'backend' y renombra la carpeta principal a 'dataset'.")
        print("3. Asegúrate de que dentro de 'dataset' esté la carpeta 'PlantVillage' con las carpetas de 'Potato___...'")
        return

    # Preparar los datos (Data Augmentation para mejorar el entrenamiento)
    train_datagen = ImageDataGenerator(
        rescale=1./255,
        rotation_range=20,
        width_shift_range=0.2,
        height_shift_range=0.2,
        shear_range=0.2,
        zoom_range=0.2,
        horizontal_flip=True,
        fill_mode='nearest',
        validation_split=0.2  # Usar 20% para validar
    )

    print("⏳ Cargando imágenes...")

    # Generador de entrenamiento
    train_generator = train_datagen.flow_from_directory(
        DATASET_DIR,
        target_size=IMG_SIZE,
        batch_size=BATCH_SIZE,
        class_mode='categorical',
        subset='training',
        shuffle=True
    )

    # Generador de validación
    validation_generator = train_datagen.flow_from_directory(
        DATASET_DIR,
        target_size=IMG_SIZE,
        batch_size=BATCH_SIZE,
        class_mode='categorical',
        subset='validation'
    )

    # Verificar clases encontradas
    class_names = list(train_generator.class_indices.keys())
    print(f"✅ Clases encontradas: {class_names}")

    # Solo queremos entrenar con Papas (Potato), filtrar si hay otras carpetas es automático si solo pones las de papa,
    # pero si bajas todo PlantVillage, esto entrenará con TODO.
    # RECOMENDACIÓN: Borra las carpetas que no sean de Potato antes de entrenar si bajaste el completo.

    # --- MODELO (Transfer Learning con MobileNetV2) ---
    base_model = MobileNetV2(
        weights='imagenet', include_top=False, input_shape=(224, 224, 3))

    # Congelar el modelo base para no dañar lo que ya sabe
    base_model.trainable = False

    # Añadir nuestras capas personalizadas al final
    x = base_model.output
    x = GlobalAveragePooling2D()(x)
    x = Dense(128, activation='relu')(x)
    x = Dropout(0.5)(x)  # Evitar sobreajuste
    predictions = Dense(len(class_names), activation='softmax')(x)

    model = Model(inputs=base_model.input, outputs=predictions)

    # Compilar
    model.compile(optimizer=Adam(learning_rate=LEARNING_RATE),
                  loss='categorical_crossentropy',
                  metrics=['accuracy'])

    print("🚀 Iniciando entrenamiento... (Esto puede tardar unos minutos)")

    # Entrenar
    history = model.fit(
        train_generator,
        steps_per_epoch=train_generator.samples // BATCH_SIZE,
        validation_data=validation_generator,
        validation_steps=validation_generator.samples // BATCH_SIZE,
        epochs=EPOCHS
    )

    # Guardar el modelo
    save_path = "../potato_model.h5"
    model.save(save_path)
    print(f"🎉 Modelo guardado exitosamente en: {os.path.abspath(save_path)}")

    # Guardar las etiquetas de las clases para usarlas en el backend
    with open("../class_indices.txt", "w") as f:
        f.write(str(class_names))
    print("📝 Índices de clases guardados.")


if __name__ == "__main__":
    train_model()
