import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;
import 'potato_wiki_screen.dart';

// --- CONFIGURATION ---
// IP del servidor backend (Simulación)
const String backendUrl = 'http://172.20.243.104:8000/predict';
// ---------------------

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Obtener cámaras disponibles
  final cameras = await availableCameras();
  final firstCamera = cameras.first;

  runApp(AgriScanApp(camera: firstCamera));
}

class AgriScanApp extends StatelessWidget {
  final CameraDescription camera;
  const AgriScanApp({super.key, required this.camera});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AgriScan',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32), // Verde Bosque
          secondary: const Color(0xFFFFA000), // Amarillo Uvilla
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      ),
      home: WelcomeScreen(camera: camera),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  final CameraDescription camera;
  const WelcomeScreen({super.key, required this.camera});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.eco_rounded, size: 80, color: Colors.white),
              ),
              const SizedBox(height: 24),
              const Text(
                "AgriScan",
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Detección Inteligente de\nEnfermedades en Papa",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AgriScanModernPage(camera: camera),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFA000),
                          foregroundColor: Colors.black87,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          "COMENZAR ESCANEO",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PotatoWikiModern(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          "ENCICLOPEDIA PAPA",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class AgriScanModernPage extends StatefulWidget {
  final CameraDescription camera;
  const AgriScanModernPage({super.key, required this.camera});

  @override
  State<AgriScanModernPage> createState() => _AgriScanModernPageState();
}

class _AgriScanModernPageState extends State<AgriScanModernPage> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  
  String? _imagePath;
  String? _prediction;
  bool _isAnalyzing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.high,
      enableAudio: false,
    );
    _initializeControllerFuture = _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _takePicture() async {
    try {
      await _initializeControllerFuture;
      final image = await _controller.takePicture();
      
      setState(() {
        _imagePath = image.path;
        _isAnalyzing = true;
        _errorMessage = null;
        _prediction = null;
      });

      await _analyzeImage(image.path);
    } catch (e) {
      setState(() {
        _errorMessage = "Error cámara: $e";
        _isAnalyzing = false;
      });
    }
  }

  Future<void> _analyzeImage(String path) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(backendUrl));
      request.files.add(await http.MultipartFile.fromPath('file', path));

      // Timeout de 30s para soportar el delay de la simulación
      var response = await request.send().timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var json = jsonDecode(responseData);
        
        setState(() {
          _prediction = json['prediction'];
          _isAnalyzing = false;
        });
      } else {
        throw Exception("Error servidor: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        _errorMessage = "No se pudo conectar.\nVerifica la red.";
        _isAnalyzing = false;
      });
    }
  }

  void _resetCamera() {
    setState(() {
      _imagePath = null;
      _prediction = null;
      _errorMessage = null;
      _isAnalyzing = false;
    });
  }

  Color _getStatusColor() {
    if (_prediction == null) return Colors.grey;
    if (_prediction!.toLowerCase().contains("healthy") || 
        _prediction!.toLowerCase().contains("sana")) {
      return const Color(0xFF2E7D32); // Green
    }
    if (_prediction!.toLowerCase().contains("invalid") || 
        _prediction!.toLowerCase().contains("no es una hoja")) {
      return Colors.grey.shade700;
    }
    return const Color(0xFFD32F2F); // Red for disease
  }

  String _getDisplayTitle() {
    if (_prediction == null) return "Analizando...";
    if (_prediction == "Potato___healthy") return "Planta Sana";
    if (_prediction == "Potato___Early_blight") return "Tizón Temprano";
    if (_prediction == "Potato___Late_blight") return "Tizón Tardío";
    if (_prediction == "Invalid Image") return "No detectado";
    return _prediction!;
  }

  String _getDisplayDescription() {
    if (_prediction == null) return "Procesando imagen...";
    if (_prediction == "Potato___healthy") return "La planta se encuentra en buen estado.";
    if (_prediction == "Potato___Early_blight") return "Se detectaron signos de Tizón Temprano. Requiere atención.";
    if (_prediction == "Potato___Late_blight") return "Se detectaron signos de Tizón Tardío. Tratamiento urgente.";
    if (_prediction == "Invalid Image") return "La imagen no parece ser una hoja de papa.";
    return "Resultado del análisis.";
  }

  IconData _getStatusIcon() {
    if (_prediction == null) return Icons.search;
    if (_prediction!.toLowerCase().contains("healthy")) return Icons.check_circle;
    if (_prediction!.toLowerCase().contains("invalid")) return Icons.help_outline;
    return Icons.warning_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Camera Layer
          Positioned.fill(
            child: _imagePath == null
                ? FutureBuilder<void>(
                    future: _initializeControllerFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        return CameraPreview(_controller);
                      }
                      return const Center(child: CircularProgressIndicator());
                    },
                  )
                : Image.file(File(_imagePath!), fit: BoxFit.cover),
          ),

          // 2. Overlay Gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.4),
                    Colors.transparent,
                    Colors.black.withOpacity(0.6),
                  ],
                ),
              ),
            ),
          ),

          // 3. Top Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    const Text(
                      "AgriScan",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 40), // Balance
                  ],
                ),
              ),
            ),
          ),

          // 4. Bottom Controls or Result
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isAnalyzing) ...[
                    const CircularProgressIndicator(color: Color(0xFF2E7D32)),
                    const SizedBox(height: 16),
                    const Text(
                      "Analizando cultivo...",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 16),
                  ] else if (_prediction != null || _errorMessage != null) ...[
                    // Result View
                    if (_errorMessage != null)
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                        textAlign: TextAlign.center,
                      )
                    else
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _getStatusColor().withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _getStatusIcon(),
                              size: 48,
                              color: _getStatusColor(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _getDisplayTitle(),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: _getStatusColor(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _getDisplayDescription(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _resetCamera,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text("NUEVO ESCANEO", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ] else ...[
                    // Initial Camera View
                    const Text(
                      "Apunta a la hoja de papa",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),
                    GestureDetector(
                      onTap: _takePicture,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2E7D32).withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 32),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
