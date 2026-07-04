import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'avatar_api.dart';
import 'virtualwardrobescreen.dart';

enum BodyType { slim, average, toned, muscular, overweight }

class ThreeDScanScreen extends StatefulWidget {
  const ThreeDScanScreen({super.key});

  @override
  State<ThreeDScanScreen> createState() => _ThreeDScanScreenState();
}

class _ThreeDScanScreenState extends State<ThreeDScanScreen> {
  final TextEditingController _outfitTitleController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  BodyType _selectedBodyType = BodyType.average;
  String _scanInstructions = "Position yourself 6-8 feet away in good lighting.";
  bool _isScanning = false;
  double _uploadProgress = 0.0;

  XFile? _capturedImage;
  String? _generatedModelUrl;

  static const Color lightGreenBackground = Color(0xFFF0F5E6);
  static final Color darkGreenAccent = const Color(0xFF83A072);
  static const Color buttonColor = Colors.black;
  static const String customFont = 'CustomHandwrittenFont';

  @override
  void initState() {
    super.initState();
    _heightController.text = "175";
    _weightController.text = "70";
    _testApiConnection();
  }

  @override
  void dispose() {
    _outfitTitleController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _testApiConnection() async {
    final isConnected = await AvatarAPI.testConnection();
    if (!mounted) return;

    if (!isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Warning: Could not reach avatar server.'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _takePictureAndGenerateAvatar() async {
    // Validation
    if (_heightController.text.trim().isEmpty || _weightController.text.trim().isEmpty) {
      _showErrorDialog('Missing Information', 'Please enter both height and weight.');
      return;
    }

    final height = double.tryParse(_heightController.text.trim());
    final weight = double.tryParse(_weightController.text.trim());

    if (height == null || height < 100 || height > 250) {
      _showErrorDialog('Invalid Height', 'Please enter a valid height (100-250 cm).');
      return;
    }

    if (weight == null || weight < 30 || weight > 200) {
      _showErrorDialog('Invalid Weight', 'Please enter a valid weight (30-200 kg).');
      return;
    }

    try {
      final picker = ImagePicker();

      setState(() {
        _scanInstructions = "Opening camera...";
      });

      final pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (!mounted) return;

      if (pickedFile == null) {
        setState(() {
          _scanInstructions = "Scan cancelled. Reposition yourself.";
        });
        return;
      }

      setState(() {
        _isScanning = true;
        _uploadProgress = 0.0;
        _scanInstructions = "Processing your image...";
        _capturedImage = pickedFile;
        _generatedModelUrl = null;
      });

      _updateProgress();

      // FIXED: Use readAsBytes() from XFile directly instead of File
      final imageBytes = await pickedFile.readAsBytes();

      final avatarUrl = await AvatarAPI.uploadPhotoForAvatar(
        imageBytes: imageBytes,
        fileName: 'body_scan_${DateTime.now().millisecondsSinceEpoch}.jpg',
        height: height.toString(),
        weight: weight.toString(),
        bodyType: _selectedBodyType.toString().split('.').last,
        outfitTitle: _outfitTitleController.text.trim().isEmpty
            ? null
            : _outfitTitleController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _isScanning = false;
        _uploadProgress = 1.0;
      });

      if (avatarUrl != null && avatarUrl.isNotEmpty) {
        setState(() {
          _generatedModelUrl = avatarUrl;
          _scanInstructions = "3D Avatar Ready! Tap BROWSE OUTFITS.";
        });
        _showSuccessDialog(avatarUrl);
      } else {
        setState(() {
          _scanInstructions = "Generation failed. Try retaking the picture.";
          _capturedImage = null;
        });
        _showErrorDialog('Generation Failed', 'Received invalid model URL.');
      }
    } catch (e) {
      print("❌ Error during scan/upload: $e");

      if (!mounted) return;

      setState(() {
        _isScanning = false;
        _scanInstructions = "Scan Failed. Please try again.";
        _capturedImage = null;
      });

      String errorMessage = e.toString();
      if (errorMessage.contains('No internet connection')) {
        errorMessage = 'No internet connection. Please check your network.';
      } else if (errorMessage.contains('timed out')) {
        errorMessage = 'Request timed out. Please check your connection and try again.';
      } else if (errorMessage.contains('Server error')) {
        errorMessage = 'Server is currently unavailable. Please try again later.';
      } else {
        errorMessage = errorMessage.replaceAll('Exception:', '').trim();
      }

      _showErrorDialog('Scan Failed', errorMessage);
    }
  }

  void _updateProgress() {
    Future.delayed(const Duration(milliseconds: 800), () {
      if (_isScanning && mounted) {
        setState(() {
          if (_uploadProgress < 0.3) {
            _uploadProgress += 0.05;
            _scanInstructions = "Uploading image...";
          } else if (_uploadProgress < 0.6) {
            _uploadProgress += 0.03;
            _scanInstructions = "Analyzing body structure...";
          } else if (_uploadProgress < 0.9) {
            _uploadProgress += 0.02;
            _scanInstructions = "Generating 3D model...";
          } else {
            _uploadProgress = 0.95;
            _scanInstructions = "Finalizing avatar...";
          }
        });
        if (_uploadProgress < 0.95) {
          _updateProgress();
        }
      }
    });
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 8),
            Flexible(child: Text(title)),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(String avatarUrl) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.check_circle, color: Colors.green, size: 32),
            SizedBox(width: 8),
            Text('Success! 🎉'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('Your 3D avatar has been generated!'),
            SizedBox(height: 12),
            Text('You can now view and rotate your avatar below.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('View Avatar'),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyTypeChip(BodyType type) {
    final label = type.toString().split('.').last.toUpperCase();
    final isSelected = _selectedBodyType == type;

    return Padding(
      padding: const EdgeInsets.only(right: 8.0, bottom: 8.0),
      child: GestureDetector(
        onTap: () => setState(() => _selectedBodyType = type),
        child: Chip(
          label: Text(
            label,
            style: TextStyle(
              fontFamily: customFont,
              color: isSelected ? Colors.white : Colors.black,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          backgroundColor: isSelected ? darkGreenAccent : Colors.white,
          side: BorderSide(color: darkGreenAccent, width: isSelected ? 0 : 1.5),
          elevation: isSelected ? 4 : 0,
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: const TextStyle(
              fontFamily: customFont,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            )),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide.none),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            hintText: label.contains('HEIGHT')
                ? 'e.g., 175'
                : label.contains('WEIGHT')
                ? 'e.g., 70'
                : '',
          ),
          style: const TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewColor = darkGreenAccent.withAlpha((0.5 * 255).toInt());

    return Scaffold(
      backgroundColor: lightGreenBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
        title: const Text(
          'VIRTUAL TRY-ON',
          style: TextStyle(
              fontFamily: customFont, fontSize: 24, color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Instructions Bar
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isScanning ? Colors.orange[100] : Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _isScanning ? Colors.orange : Colors.blue,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isScanning ? Icons.upload : Icons.info_outline,
                    color: _isScanning ? Colors.orange : Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _scanInstructions,
                      style: TextStyle(
                        fontFamily: customFont,
                        fontSize: 14,
                        color: _isScanning
                            ? Colors.orange[900]
                            : Colors.blue[900],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),

            // 3D Model Viewer / Preview
            Container(
              height: 350,
              width: double.infinity,
              decoration: BoxDecoration(
                color: previewColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: _isScanning
                  ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _scanInstructions,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: customFont,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 15),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Column(
                      children: [
                        LinearProgressIndicator(
                          value: _uploadProgress,
                          backgroundColor: Colors.white30,
                          valueColor:
                          const AlwaysStoppedAnimation<Color>(
                              Colors.white),
                          minHeight: 8,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${(_uploadProgress * 100).toInt()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
                  : (_generatedModelUrl != null &&
                  _generatedModelUrl!.isNotEmpty
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ModelViewer(
                  key: ValueKey(_generatedModelUrl),
                  src: _generatedModelUrl!,
                  alt: "3D Avatar",
                  ar: false,
                  autoRotate: true,
                  cameraControls: true,
                  backgroundColor: darkGreenAccent,
                ),
              )
                  : (_capturedImage != null
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: FutureBuilder<File>(
                  future: Future.value(File(_capturedImage!.path)),
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data!.existsSync()) {
                      return Image.file(
                        snapshot.data!,
                        fit: BoxFit.contain,
                      );
                    }
                    return const Center(
                      child: Icon(Icons.image, size: 80, color: Colors.white70),
                    );
                  },
                ),
              )
                  : const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.person,
                        size: 80, color: Colors.white70),
                    SizedBox(height: 15),
                    Text(
                      'Avatar Preview',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Padding(
                      padding:
                      EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        'Fill in your details below and tap START SCAN',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ))),
            ),
            const SizedBox(height: 20),

            // Input Fields
            _buildInputField('OUTFIT TITLE (Optional)', _outfitTitleController),
            Row(
              children: [
                Expanded(
                    child: _buildInputField('HEIGHT (cm)', _heightController,
                        keyboardType: TextInputType.number)),
                const SizedBox(width: 15),
                Expanded(
                    child: _buildInputField('WEIGHT (kg)', _weightController,
                        keyboardType: TextInputType.number)),
              ],
            ),

            // Body Type Selection
            const Text('BODY TYPE',
                style: TextStyle(
                  fontFamily: customFont,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                )),
            const SizedBox(height: 8),
            Wrap(children: BodyType.values.map(_buildBodyTypeChip).toList()),
            const SizedBox(height: 30),

            // START SCAN Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isScanning ? null : _takePictureAndGenerateAvatar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isScanning ? Colors.grey : buttonColor,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  elevation: _isScanning ? 0 : 5,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isScanning ? Icons.hourglass_empty : Icons.camera_alt,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _isScanning ? 'SCANNING...' : 'START SCAN',
                      style: const TextStyle(
                          fontFamily: customFont,
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            // BROWSE FOR OUTFITS Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  if (_generatedModelUrl != null &&
                      _generatedModelUrl!.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => VirtualWardrobeScreen(
                          avatarUrl: _generatedModelUrl!,
                          userMeasurements: {
                            'height': _heightController.text,
                            'weight': _weightController.text,
                            'bodyType':
                            _selectedBodyType.toString().split('.').last,
                          },
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please generate your avatar first!'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  side: const BorderSide(color: buttonColor, width: 2),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.checkroom, color: buttonColor),
                    SizedBox(width: 10),
                    Text(
                      'BROWSE FOR OUTFITS',
                      style: TextStyle(
                          fontFamily: customFont,
                          fontSize: 20,
                          color: buttonColor,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}