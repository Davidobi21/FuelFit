import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScanFoodPage extends StatefulWidget {
  const ScanFoodPage({super.key});

  @override
  State<ScanFoodPage> createState() => _ScanFoodPageState();
}

class _ScanFoodPageState extends State<ScanFoodPage> {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isFlashOn = false;
  double _currentZoom = 1.0;
  int _selectedScanMode = 0; // 0=Scan Food, 1=Barcode, 2=Food label
  bool _showTutorial = false;
  String _tutorialTitle = '';
  String _tutorialDescription = '';
  Widget? _tutorialImage;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _checkAndShowTutorial();
  }

  Future<void> _checkAndShowTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenFoodLabelTutorial =
        prefs.getBool('seen_food_label_tutorial') ?? false;

    if (!hasSeenFoodLabelTutorial) {
      // Show food label tutorial first
      await Future.delayed(Duration(milliseconds: 500));
      if (mounted) {
        _showFoodLabelTutorial();
      }
    }
  }

  void _showFoodLabelTutorial() {
    setState(() {
      _showTutorial = true;
      _tutorialTitle = 'Nutrition Label Scanner';
      _tutorialDescription =
          'Get nutrition details from any label to track\nyour intake accurately.';
      _tutorialImage = Image.asset(
        'assets/icon/fuelfit_logo_square.png', // Placeholder - replace with nutrition label image
        width: 300,
        height: 200,
        fit: BoxFit.contain,
      );
    });
  }

  void _showBarcodeTutorial() {
    setState(() {
      _showTutorial = true;
      _tutorialTitle = 'Barcode Scanner';
      _tutorialDescription = 'Align the barcode within the frame.';
      _tutorialImage = Container(
        width: 300,
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: Center(
          child: Icon(
            Icons.qr_code_2,
            size: 100,
            color: Colors.white,
          ),
        ),
      );
    });
  }

  Future<void> _dismissTutorial() async {
    final prefs = await SharedPreferences.getInstance();

    if (_tutorialTitle == 'Nutrition Label Scanner') {
      await prefs.setBool('seen_food_label_tutorial', true);

      // After dismissing food label tutorial, check if we should show barcode tutorial
      final hasSeenBarcodeTutorial =
          prefs.getBool('seen_barcode_tutorial') ?? false;
      if (!hasSeenBarcodeTutorial) {
        setState(() {
          _showTutorial = false;
        });
        await Future.delayed(Duration(milliseconds: 300));
        if (mounted) {
          _showBarcodeTutorial();
        }
        return;
      }
    } else if (_tutorialTitle == 'Barcode Scanner') {
      await prefs.setBool('seen_barcode_tutorial', true);
    }

    setState(() {
      _showTutorial = false;
    });
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        // Find back camera, fallback to first camera if not found
        final backCamera = _cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.back,
          orElse: () => _cameras[0],
        );
        _cameraController = CameraController(
          backCamera,
          ResolutionPreset.high,
        );
        await _cameraController!.initialize();
        if (mounted) {
          setState(() {});
        }
      }
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  void _toggleFlash() {
    setState(() {
      _isFlashOn = !_isFlashOn;
    });
    _cameraController
        ?.setFlashMode(_isFlashOn ? FlashMode.torch : FlashMode.off);
  }

  void _setZoom(double zoom) {
    setState(() {
      _currentZoom = zoom;
    });
    _cameraController?.setZoomLevel(zoom);
  }

  Future<void> _takePicture() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    try {
      final image = await _cameraController!.takePicture();
      // TODO: Process the image and extract food information
      print('Image captured: ${image.path}');
    } catch (e) {
      print('Error taking picture: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return Container(
        margin: EdgeInsets.only(top: 60),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Container(
      margin: EdgeInsets.only(top: 60),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Camera preview
          Positioned.fill(
            child: CameraPreview(_cameraController!),
          ),

          // Top buttons
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Close button
                  _buildTopButton(
                    Icons.close,
                    () => Navigator.pop(context),
                  ),
                  // Help button
                  _buildTopButton(
                    Icons.help,
                    () {
                      // TODO: Show help dialog
                    },
                  ),
                ],
              ),
            ),
          ),

          // Scan frame corners
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              height: MediaQuery.of(context).size.height * 0.5,
              child: Stack(
                children: [
                  _buildCorner(Alignment.topLeft, true, true),
                  _buildCorner(Alignment.topRight, false, true),
                  _buildCorner(Alignment.bottomLeft, true, false),
                  _buildCorner(Alignment.bottomRight, false, false),
                ],
              ),
            ),
          ),

          // Zoom controls
          Positioned(
            bottom: 280,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildZoomButton('.5x', 0.5),
                SizedBox(width: 16),
                _buildZoomButton('1x', 1.0),
              ],
            ),
          ),

          // Bottom controls
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding:
                  EdgeInsets.only(bottom: 40, top: 20, left: 16, right: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Scan mode buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildScanModeButton('Scan Food', 0, Icons.photo_camera),
                      SizedBox(width: 12),
                      _buildScanModeButton('Barcode', 1, Icons.qr_code_2),
                      SizedBox(width: 12),
                      _buildScanModeButton('Food label', 2, Icons.receipt_long),
                    ],
                  ),
                  SizedBox(height: 24),
                  // Camera controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // Flash toggle
                      _buildBottomIconButton(
                        _isFlashOn ? Icons.flash_on : Icons.flash_off,
                        _toggleFlash,
                      ),
                      // Capture button
                      GestureDetector(
                        onTap: _takePicture,
                        child: Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.grey[300]!,
                              width: 4,
                            ),
                          ),
                        ),
                      ),
                      // Gallery button
                      _buildBottomIconButton(
                        Icons.photo_library,
                        () {
                          // TODO: Open gallery
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Tutorial overlay
          if (_showTutorial)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.85),
                child: SafeArea(
                  child: Column(
                    children: [
                      // Top buttons (still visible)
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildTopButton(
                              Icons.close,
                              () {
                                _dismissTutorial();
                                Navigator.pop(context);
                              },
                            ),
                            _buildTopButton(
                              Icons.help,
                              () {},
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Tutorial image/icon
                              if (_tutorialImage != null) _tutorialImage!,

                              SizedBox(height: 40),

                              // Title
                              Text(
                                _tutorialTitle,
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              SizedBox(height: 16),

                              // Description
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 40),
                                child: Text(
                                  _tutorialDescription,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[400],
                                    height: 1.5,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),

                              SizedBox(height: 40),

                              // Got it button
                              GestureDetector(
                                onTap: _dismissTutorial,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 60,
                                    vertical: 18,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Text(
                                    'Got it',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 200), // Space for bottom controls
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTopButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildCorner(Alignment alignment, bool isLeft, bool isTop) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          border: Border(
            left: isLeft
                ? BorderSide(color: Colors.white, width: 3)
                : BorderSide.none,
            right: !isLeft
                ? BorderSide(color: Colors.white, width: 3)
                : BorderSide.none,
            top: isTop
                ? BorderSide(color: Colors.white, width: 3)
                : BorderSide.none,
            bottom: !isTop
                ? BorderSide(color: Colors.white, width: 3)
                : BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildZoomButton(String label, double zoom) {
    final isSelected = _currentZoom == zoom;
    return GestureDetector(
      onTap: () => _setZoom(zoom),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildScanModeButton(String label, int index, IconData icon) {
    final isSelected = _selectedScanMode == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedScanMode = index;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Color(0xFF2C2C2E),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? Color(0xFF1C1C1C) : Colors.white,
                size: 24,
              ),
              SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Color(0xFF1C1C1C) : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomIconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}
