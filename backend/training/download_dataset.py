import os
import shutil

import kagglehub


def setup_dataset():
    print("⏳ Descargando dataset desde Kaggle (esto puede tardar un poco)...")

    # Download latest version
    try:
        path = kagglehub.dataset_download("arjuntejaswi/plant-village")
        print("✅ Dataset descargado en caché:", path)
    except Exception as e:
        print(f"❌ Error al descargar: {e}")
        return

    # Definir destino: backend/dataset/PlantVillage
    current_dir = os.path.dirname(os.path.abspath(__file__))
    destination_root = os.path.abspath(os.path.join(current_dir, "../dataset"))
    destination_plant_village = os.path.join(destination_root, "PlantVillage")

    # Crear carpetas de destino
    if not os.path.exists(destination_plant_village):
        os.makedirs(destination_plant_village)
        print(f"📂 Carpeta creada: {destination_plant_village}")

    # Las clases que nos interesan (Papa)
    potato_classes = ["Potato___Early_blight",
                      "Potato___Late_blight", "Potato___healthy"]

    # Buscar dónde están las carpetas de imágenes dentro de lo descargado
    # A veces la estructura es path/PlantVillage/Potato... o path/Potato...
    source_root = path
    if os.path.exists(os.path.join(path, "PlantVillage")):
        source_root = os.path.join(path, "PlantVillage")

    print(f"🔄 Copiando imágenes de Papa a tu proyecto...")

    copied_count = 0
    for class_name in potato_classes:
        src_path = os.path.join(source_root, class_name)
        dst_path = os.path.join(destination_plant_village, class_name)

        if os.path.exists(src_path):
            # Si ya existe en destino, borrar para actualizar
            if os.path.exists(dst_path):
                shutil.rmtree(dst_path)

            shutil.copytree(src_path, dst_path)
            print(f"   ✅ Clase copiada: {class_name}")
            copied_count += 1
        else:
            print(f"   ⚠️ No se encontró la carpeta origen: {src_path}")

    if copied_count > 0:
        print("\n🎉 ¡Éxito! El dataset está listo.")
        print(f"📍 Ubicación: {destination_plant_village}")
        print("👉 Ahora ejecuta: python train.py")
    else:
        print("\n❌ No se pudieron copiar las imágenes. Verifica la descarga.")


if __name__ == "__main__":
    setup_dataset()
