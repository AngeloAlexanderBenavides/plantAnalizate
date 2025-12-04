# 🥔 AgriScan

**AgriScan** es una solución móvil inteligente diseñada para ayudar a los agricultores a detectar enfermedades en cultivos de papa de manera rápida y eficiente. Utilizando una arquitectura cliente-servidor, la aplicación permite capturar imágenes de las hojas y recibir un diagnóstico instantáneo.

## ✨ Características Principales

- 📸 **Escáner de Enfermedades**: Captura fotos directamente desde la app para analizar la salud de la planta.x
- 🔍 **Detección de Patologías**: Identifica condiciones como:
  - ✅ Planta Sana (Healthy)
  - ⚠️ Tizón Temprano (Early Blight)
  - 🚨 Tizón Tardío (Late Blight)
- 📖 **Enciclopedia Papa**: Una sección educativa completa con:
  - Información sobre variedades de papa (Superchola, Única, Capiro, etc.).
  - Tips de cultivo (Riego, Luz, Plagas).
  - Fichas técnicas con usos culinarios y tiempos de cosecha.
- 🎨 **Interfaz Moderna**: Diseño limpio con animaciones fluidas (Hero animations, FadeIn) y modo oscuro/claro adaptado.

## 🛠️ Tecnologías Utilizadas

- **Frontend (Móvil)**: [Flutter](https://flutter.dev/) (Dart)
  - `camera`: Para gestión de hardware.
  - `http`: Para comunicación con el backend.
- **Backend (API)**: [FastAPI](https://fastapi.tiangolo.com/) (Python)
  - Actualmente configurado en **Modo Simulación** para demostraciones estables sin dependencia de modelos pesados en tiempo real.

## 📂 Estructura del Proyecto

```
APPDEBER/
├── backend/            # Servidor API (Python/FastAPI)
│   ├── main.py         # Lógica del servidor y simulación
│   └── dataset/        # (Opcional) Datos de entrenamiento
│
└── mobile_app/         # Aplicación Flutter
    ├── lib/
    │   ├── main.dart             # Pantalla principal y lógica de escaneo
    │   └── potato_wiki_screen.dart # Enciclopedia y detalles
    └── pubspec.yaml    # Dependencias de Flutter
```

## 🚀 Guía de Instalación y Ejecución

### Prerrequisitos

- Flutter SDK instalado.
- Python 3.8+ instalado.
- Dispositivo Android/iOS o Emulador.

### 1. Configurar el Backend

El backend procesa las solicitudes de la app.

```bash
cd backend
# Instalar dependencias (si es necesario)
pip install fastapi uvicorn

# Ejecutar el servidor
uvicorn main:app --host 0.0.0.0 --port 8000
```

_Nota: El servidor escuchará en todas las interfaces de red._

### 2. Configurar la App Móvil

1.  Abre una terminal y obtén tu dirección IP local (ej. `ipconfig` en Windows).
2.  Abre el archivo `mobile_app/lib/main.dart`.
3.  Busca la constante `backendUrl` y actualízala con tu IP:
    ```dart
    const String backendUrl = 'http://TU_IP_AQUI:8000/predict';
    ```
4.  Ejecuta la aplicación:
    ```bash
    cd mobile_app
    flutter run
    ```

## 🧪 Modo Demostración (Simulación)

Para garantizar una presentación fluida, el backend actual opera en un ciclo predecible de respuestas cada vez que se envía una imagen:

1.  **Sana**
2.  **Tizón Temprano**
3.  **Tizón Tardío**
4.  **Imagen Inválida**

Esto permite mostrar todos los estados de la aplicación sin necesidad de tener muestras físicas de plantas enfermas a mano.

---

Desarrollado para el proyecto de Séptimo Semestre.
