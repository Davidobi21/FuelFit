import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../food_scanning/data/food_scanning_data_source.dart';
import '../food_scanning/domain/entities/global_food_entity.dart';

class ScanFoodPage extends StatefulWidget {
  const ScanFoodPage({super.key});

  @override
  State<ScanFoodPage> createState() => _ScanFoodPageState();
}

class _ScanFoodPageState extends State<ScanFoodPage> {
  CameraController? _cameraController;
  MobileScannerController? _barcodeScannerController;
  List<CameraDescription> _cameras = [];
  bool _isFlashOn = false;
  double _currentZoom = 1.0;
  int _selectedScanMode = 0; // 0=Scan Food, 1=Barcode, 2=Food label
  bool _showTutorial = false;
  String _tutorialTitle = '';
  String _tutorialDescription = '';
  Widget? _tutorialImage;
  bool _isProcessingBarcode = false;

  late FoodScanningDataSource _foodDataSource;

  @override
  void initState() {
    super.initState();
    _foodDataSource = FoodScanningDataSource(Supabase.instance.client);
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

  void _initializeBarcodeScanner() {
    if (_barcodeScannerController == null) {
      _barcodeScannerController = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        facing: CameraFacing.back,
      );
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _barcodeScannerController?.dispose();
    super.dispose();
  }

  void _toggleFlash() {
    setState(() {
      _isFlashOn = !_isFlashOn;
    });
    if (_selectedScanMode == 1) {
      // Barcode mode
      _barcodeScannerController?.toggleTorch();
    } else {
      // Camera mode
      _cameraController
          ?.setFlashMode(_isFlashOn ? FlashMode.torch : FlashMode.off);
    }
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

  Future<void> _handleBarcodeDetection(BarcodeCapture capture) async {
    if (_isProcessingBarcode) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final barcode = barcodes.first.rawValue;
    if (barcode == null || barcode.isEmpty) return;

    setState(() {
      _isProcessingBarcode = true;
    });

    try {
      // Show loading dialog
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => Center(
            child: Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Looking up barcode...'),
                ],
              ),
            ),
          ),
        );
      }

      // Lookup food by barcode
      final food = await _foodDataSource.lookupFoodByBarcode(barcode);

      if (mounted) {
        Navigator.pop(context); // Close loading dialog

        if (food != null) {
          // Show food details dialog
          _showFoodDetailsDialog(food);
        } else {
          // Show not found dialog
          _showBarcodeNotFoundDialog(barcode);
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error looking up barcode: $e')),
        );
      }
    } finally {
      setState(() {
        _isProcessingBarcode = false;
      });
    }
  }

  void _showFoodDetailsDialog(GlobalFoodEntity food) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(food.displayName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (food.brand != null) ...[
                Text('Brand: ${food.brand}',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
              ],
              if (food.imageUrl != null) ...[
                Image.network(food.imageUrl!, height: 150, fit: BoxFit.contain),
                SizedBox(height: 16),
              ],
              Text('Nutrition per 100g:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              _buildNutrientRow(
                  'Calories', '${food.calories.toStringAsFixed(0)} kcal'),
              _buildNutrientRow(
                  'Protein', '${food.protein.toStringAsFixed(1)}g'),
              _buildNutrientRow(
                  'Carbs', '${food.carbohydrates.toStringAsFixed(1)}g'),
              _buildNutrientRow('Fat', '${food.fat.toStringAsFixed(1)}g'),
              if (food.fiber > 0)
                _buildNutrientRow('Fiber', '${food.fiber.toStringAsFixed(1)}g'),
              if (food.sugar > 0)
                _buildNutrientRow('Sugar', '${food.sugar.toStringAsFixed(1)}g'),
              SizedBox(height: 8),
              Text('Source: ${food.sourceDisplayName}',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context, food); // Return food to previous screen
            },
            child: Text('Add to Meal'),
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showBarcodeNotFoundDialog(String barcode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Food Not Found'),
        content:
            Text('The barcode "$barcode" was not found in our database.\n\n'
                'You can try:\n'
                '• Scanning again\n'
                '• Searching manually\n'
                '• Adding it as a custom food'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Try Again'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Navigate to manual food entry
            },
            child: Text('Add Manually'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Initialize barcode scanner when in barcode mode
    if (_selectedScanMode == 1) {
      _initializeBarcodeScanner();
    }

    // Show barcode scanner in barcode mode
    if (_selectedScanMode == 1 && _barcodeScannerController != null) {
      return _buildBarcodeScanner();
    }

    // Show camera preview for other modes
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

    return _buildCameraView();
  }

  Widget _buildBarcodeScanner() {
    return Container(
      margin: EdgeInsets.only(top: 60),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Barcode scanner
          Positioned.fill(
            child: MobileScanner(
              controller: _barcodeScannerController!,
              onDetect: _handleBarcodeDetection,
              scanWindow: Rect.fromCenter(
                center: Offset(
                  MediaQuery.of(context).size.width / 2,
                  MediaQuery.of(context).size.height / 2,
                ),
                width: MediaQuery.of(context).size.width * 0.8,
                height: 200,
              ),
              overlayBuilder: (context, constraints) =>
                  _buildBarcodeOverlay(context, constraints),
            ),
          ),

          // Top buttons
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTopButton(Icons.close, () => Navigator.pop(context)),
                  _buildTopButton(Icons.help, () {}),
                ],
              ),
            ),
          ),

          // Scan frame
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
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

          // Instructions
          Positioned(
            top: MediaQuery.of(context).size.height * 0.3,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Align barcode within frame',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),

          // Bottom controls
          _buildBottomControls(),
        ],
      ),
    );
  }

  Widget _buildCameraView() {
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
                  _buildTopButton(Icons.close, () => Navigator.pop(context)),
                  _buildTopButton(Icons.help, () {}),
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
          _buildBottomControls(),

          // Tutorial overlay
          if (_showTutorial) _buildTutorialOverlay(),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: EdgeInsets.only(bottom: 40, top: 20, left: 16, right: 16),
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
            // Camera controls (only show capture button in non-barcode mode)
            if (_selectedScanMode != 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildBottomIconButton(
                    _isFlashOn ? Icons.flash_on : Icons.flash_off,
                    _toggleFlash,
                  ),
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
                  _buildBottomIconButton(Icons.photo_library, () {}),
                ],
              )
            else
              // Just flash toggle for barcode mode
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildBottomIconButton(
                    _isFlashOn ? Icons.flash_on : Icons.flash_off,
                    _toggleFlash,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarcodeOverlay(
      BuildContext context, BoxConstraints constraints) {
    return Container(
      width: constraints.maxWidth,
      height: constraints.maxHeight,
      color: Colors.black.withOpacity(0.7), // More opaque background
      child: Stack(
        children: [
          // Scan frame with transparent center
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(
                    color: Colors.white, width: 3), // Thicker white border
                borderRadius: BorderRadius.circular(16),
              ),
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
          // Instructions
          Positioned(
            top: MediaQuery.of(context).size.height * 0.3,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Align barcode within frame',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTutorialOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.85),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildTopButton(Icons.close, () {
                      _dismissTutorial();
                      Navigator.pop(context);
                    }),
                    _buildTopButton(Icons.help, () {}),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_tutorialImage != null) _tutorialImage!,
                      SizedBox(height: 40),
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
              SizedBox(height: 200),
            ],
          ),
        ),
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
        child: Icon(icon, color: Colors.white, size: 28),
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
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}
