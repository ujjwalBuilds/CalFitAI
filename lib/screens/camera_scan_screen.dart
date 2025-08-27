import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import 'dart:math' as math;
import '../services/gemini_food_service.dart';
import 'results_screen.dart';

class CameraScanScreen extends StatefulWidget {
  const CameraScanScreen({super.key});

  @override
  State<CameraScanScreen> createState() => _CameraScanScreenState();
}

class _CameraScanScreenState extends State<CameraScanScreen> with TickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isAnalyzing = false;
  late AnimationController _scanController;
  late AnimationController _cornerController;
  late AnimationController _textController;
  late Animation<double> _scanAnimation;
  late Animation<double> _cornerAnimation;
  late Animation<double> _textOpacity;

  @override
  void initState() {
    super.initState();
    _initializeCamera();

    // Scan line animation
    _scanController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanController, curve: Curves.easeInOut),
    );

    // Corner animation
    _cornerController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _cornerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _cornerController, curve: Curves.easeInOut),
    );

    // Text animation
    _textController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeInOut),
    );
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _cameraController = CameraController(
          cameras.first,
          ResolutionPreset.high,
          enableAudio: false,
        );

        await _cameraController!.initialize();
        if (mounted) {
          setState(() {
            _isCameraInitialized = true;
          });
        }
      }
    } catch (e) {
      print('Camera initialization error: $e');
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _scanController.dispose();
    _cornerController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full screen camera preview
          _buildCameraPreview(),

          // Analysis overlay
          if (_isAnalyzing) _buildAnalysisOverlay(),

          // Scan overlay
          if (_isAnalyzing) _buildScanOverlay(),

          // Camera controls
          if (!_isAnalyzing) _buildCameraControls(),

          // Top back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (!_isCameraInitialized || _cameraController == null) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _cameraController!.value.previewSize?.height ?? 1,
          height: _cameraController!.value.previewSize?.width ?? 1,
          child: CameraPreview(_cameraController!),
        ),
      ),
    );
  }

  Widget _buildAnalysisOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: AnimatedBuilder(
          animation: _textOpacity,
          builder: (context, child) {
            return Opacity(
              opacity: _textOpacity.value,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: const Icon(
                      Icons.restaurant,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Getting your food analyzed',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'by CalFitAI',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      strokeWidth: 3,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildScanOverlay() {
    return Positioned.fill(
      child: Container(
        margin: const EdgeInsets.all(60),
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _scanAnimation,
            _cornerAnimation
          ]),
          builder: (context, child) {
            return CustomPaint(
              painter: ScanOverlayPainter(
                scanProgress: _scanAnimation.value,
                cornerProgress: _cornerAnimation.value,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }

  Widget _buildCameraControls() {
    return Positioned(
      bottom: 60,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Gallery button
            _buildControlButton(
              icon: Icons.photo_library,
              onTap: () => _pickImage(ImageSource.gallery),
            ),

            // Camera button
            GestureDetector(
              onTap: _takePicture,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey[300]!, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.camera_alt, color: Colors.black, size: 36),
              ),
            ),

            // Flash button
            _buildControlButton(
              icon: Icons.flash_auto,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }

  Future<void> _takePicture() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final image = await _cameraController!.takePicture();
      await _startAnalysis(File(image.path));
    } catch (e) {
      _showErrorSnackBar('Failed to take picture: $e');
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        await _startAnalysis(File(image.path));
      }
    } catch (e) {
      _showErrorSnackBar('Failed to capture image: $e');
    }
  }

  Future<void> _startAnalysis(File imageFile) async {
    setState(() => _isAnalyzing = true);

    // Start animations
    _cornerController.forward();
    _scanController.repeat();
    _textController.forward();

    try {
      // Analyze with Gemini
      final result = await GeminiFoodService.analyzeFood(imageFile);

      // Stop animations
      _scanController.stop();
      _cornerController.reset();
      _textController.reset();

      if (mounted) {
        setState(() => _isAnalyzing = false);

        // Navigate to results
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultsScreen(
              imageFile: imageFile,
              analysisResult: result,
            ),
          ),
        );
      }
    } catch (e) {
      _scanController.stop();
      _cornerController.reset();
      _textController.reset();
      setState(() => _isAnalyzing = false);
      _showErrorSnackBar('Analysis failed: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}

// Updated Custom painter for scan overlay
class ScanOverlayPainter extends CustomPainter {
  final double scanProgress;
  final double cornerProgress;

  ScanOverlayPainter({
    required this.scanProgress,
    required this.cornerProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final scanLinePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          Colors.blue.withOpacity(0.8),
          Colors.blue,
          Colors.blue.withOpacity(0.8),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, 2))
      ..strokeWidth = 2;

    final cornerSize = 40.0 * cornerProgress;
    final scanHeight = size.height;
    final scanY = scanHeight * scanProgress;

    // Draw scanning corners with vibrant colors
    _drawCorner(canvas, paint..color = Colors.red, const Offset(0, 0), cornerSize, true, true);
    _drawCorner(canvas, paint..color = Colors.orange, Offset(size.width, 0), cornerSize, false, true);
    _drawCorner(canvas, paint..color = Colors.blue,  Offset(0, size.height), cornerSize, true, false);
    _drawCorner(canvas, paint..color = Colors.green, Offset(size.width, size.height), cornerSize, false, false);

    // Draw scan line
    canvas.drawLine(
      Offset(0, scanY),
      Offset(size.width, scanY),
      scanLinePaint,
    );
  }

  void _drawCorner(Canvas canvas, Paint paint, Offset corner, double size, bool isLeft, bool isTop) {
    final path = Path();

    if (isTop && isLeft) {
      path.moveTo(corner.dx, corner.dy + size);
      path.lineTo(corner.dx, corner.dy);
      path.lineTo(corner.dx + size, corner.dy);
    } else if (isTop && !isLeft) {
      path.moveTo(corner.dx - size, corner.dy);
      path.lineTo(corner.dx, corner.dy);
      path.lineTo(corner.dx, corner.dy + size);
    } else if (!isTop && isLeft) {
      path.moveTo(corner.dx, corner.dy - size);
      path.lineTo(corner.dx, corner.dy);
      path.lineTo(corner.dx + size, corner.dy);
    } else {
      path.moveTo(corner.dx - size, corner.dy);
      path.lineTo(corner.dx, corner.dy);
      path.lineTo(corner.dx, corner.dy - size);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
