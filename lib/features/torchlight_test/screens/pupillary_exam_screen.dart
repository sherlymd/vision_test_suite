import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vision_test_suite/core/constants/app_colors.dart';
import 'package:vision_test_suite/core/services/torch_image_capture_service.dart';
import 'package:camera/camera.dart';
import 'dart:io';

class PupillaryExamScreen extends StatefulWidget {
  const PupillaryExamScreen({Key? key}) : super(key: key);

  @override
  State<PupillaryExamScreen> createState() => _PupillaryExamScreenState();
}

class _PupillaryExamScreenState extends State<PupillaryExamScreen> {
  final TorchImageCaptureService _captureService = TorchImageCaptureService();
  CameraController? _cameraController;
  bool _isInitialized = false;
  bool _testStarted = false;
  int _currentStep = 0;
  bool _isTorchOn = false;
  bool _isCapturing = false;
  bool _isRecording = false;
  List<String> _capturedImages = [];
  List<String> _capturedVideos = [];
  
  // Test phases
  final List<String> _testPhases = [
    'Pupil Size Assessment',
    'Direct Light Reflex',
    'Consensual Light Reflex',
    'Swinging Flashlight Test',
    'Extraocular Muscle (H-Pattern)',
  ];

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final backCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
  
      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: true, // Audio for video recording
      );

      await _cameraController!.initialize();
      if (mounted) {
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      debugPrint('Camera initialization error: $e');
    }
  }


  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  void _startTest() {
    setState(() {
      _testStarted = true;
      _currentStep = 0;
      _capturedImages.clear();
    });
  }

  Future<void> _toggleTorch() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera not ready')),
        );
      }
      return;
    }

    try {
      if (_isTorchOn) {
        await _cameraController!.setFlashMode(FlashMode.off);
      } else {
        // Explicitly set to torch
        await _cameraController!.setFlashMode(FlashMode.torch);
      }
      if (mounted) {
        setState(() {
          _isTorchOn = !_isTorchOn;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isTorchOn ? 'Flashlight ON' : 'Flashlight OFF'),
            duration: const Duration(milliseconds: 500),
          ),
        );
      }
    } catch (e) {
      debugPrint('Flash toggle error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Flash error: This device may not support torch mode while the camera is active.'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _captureImage(String label) async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;

    setState(() => _isCapturing = true);
    try {
      final XFile image = await _cameraController!.takePicture();
      final String savedPath = await _captureService.saveCapturedImage(image.path, label);
      setState(() {
        _capturedImages.add(savedPath);
      });
    } catch (e) {
      debugPrint('Error capturing image: $e');
    } finally {
      setState(() => _isCapturing = false);
    }
  }

  Future<void> _startRecording() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized || _isRecording) return;
    try {
      await _cameraController!.startVideoRecording();
      setState(() => _isRecording = true);
    } catch (e) {
      debugPrint('Error starting video recording: $e');
    }
  }

  Future<void> _stopRecording(String label) async {
    if (_cameraController == null || !_isRecording) return;
    try {
      final XFile video = await _cameraController!.stopVideoRecording();
      final String savedPath = await _captureService.saveCapturedImage(video.path, label);
      setState(() {
        _isRecording = false;
        _capturedVideos.add(savedPath);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Video saved: $label')),
      );
    } catch (e) {
      debugPrint('Error stopping video recording: $e');
    }
  }

  Future<void> _nextStep() async {
    if (_currentStep < _testPhases.length - 1) {
      setState(() {
        _currentStep++;
      });
      
      // Perform automatic flash and capture for certain steps
      if (_currentStep == 1 || _currentStep == 2) {
        await Future.delayed(const Duration(seconds: 1));
        
        // Try turning flash on FIRST, then record
        try {
          await _cameraController?.setFlashMode(FlashMode.torch);
          setState(() => _isTorchOn = true);
          await Future.delayed(const Duration(milliseconds: 500));
          await _startRecording();
        } catch (e) {
          debugPrint('Flash error in auto-step: $e');
          await _startRecording(); // Record anyway if flash fails
        }
        
        await Future.delayed(const Duration(milliseconds: 1500));
        await _cameraController?.setFlashMode(FlashMode.off);
        setState(() => _isTorchOn = false);
        await _stopRecording('pupil_reflex_${_currentStep}');
        
      } else if (_currentStep == 3) {
        // Swinging flashlight test
        await Future.delayed(const Duration(seconds: 1));
        await _startRecording();
        for (int i = 0; i < 4; i++) {
          await _toggleTorch();
          await Future.delayed(const Duration(milliseconds: 1000));
        }
        await _cameraController?.setFlashMode(FlashMode.off);
        setState(() => _isTorchOn = false);
        await _stopRecording('swinging_flashlight');
      } else if (_currentStep == 4) {
        // H-Pattern Movement
        await _cameraController?.setFlashMode(FlashMode.torch);
        setState(() => _isTorchOn = true);
        await _startRecording();
      }
    } else {
      // Test complete
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pupillary examination complete! Result analysis coming soon.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Pupillary Examination', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      backgroundColor: AppColors.backgroundColor,
      body: !_isInitialized
          ? const Center(child: CircularProgressIndicator())
          : _testStarted
              ? _buildTestInterface()
              : _buildInstructionsScreen(),
    );
  }

  Widget _buildInstructionsScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Camera Preview
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 300,
              child: CameraPreview(_cameraController!),
            ),
          ),
          const SizedBox(height: 32),
          
          // Instructions
          const Text(
            'Test Preparation',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 16),
          
          _buildInstructionItem(
            Icons.face,
            'Position your face clearly in the frame',
          ),
          _buildInstructionItem(
            Icons.light_mode,
            'Ensure adequate ambient lighting',
          ),
          _buildInstructionItem(
            Icons.videocam_off,
            'Remove glasses or contact lenses',
          ),
          _buildInstructionItem(
            Icons.flash_on,
            'Flashlight will be used during the test',
          ),
          _buildInstructionItem(
            Icons.timer,
            'Test takes approximately 2-3 minutes',
          ),
          
          const SizedBox(height: 16),
          
          // Flashlight test button
          OutlinedButton.icon(
            onPressed: _toggleTorch,
            icon: Icon(_isTorchOn ? Icons.flashlight_on : Icons.flashlight_off),
            label: Text(_isTorchOn ? 'Turn Flash Off' : 'Test Flashlight'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.orange,
              side: const BorderSide(color: Colors.orange),
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Warning
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3CD),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFC107)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber, color: Color(0xFF856404)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Bright light will be used. Not suitable for photosensitive individuals.',
                    style: const TextStyle(color: Color(0xFF856404)),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Start Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _startTest,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Start Examination',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestInterface() {
    return Column(
      children: [
        // Progress Bar
        LinearProgressIndicator(
          value: (_currentStep + 1) / _testPhases.length,
          backgroundColor: Colors.grey[800],
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
        ),
        
        // Camera Preview
        Flexible(
          flex: 3,
          child: Stack(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.orange, width: 3),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: AspectRatio(
                    aspectRatio: 3 / 4,
                    child: CameraPreview(_cameraController!),
                  ),
                ),
              ),
              if (_isCapturing || _isRecording)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isRecording) ...[
                        const Icon(Icons.circle, color: Colors.red, size: 40).animate(onPlay: (c) => c.repeat()).fadeIn().fadeOut(),
                        const Text('RECORDING', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      ] else
                        const CircularProgressIndicator(color: Colors.white),
                    ],
                  ),
                ),
              // H-Pattern Overlay
              if (_currentStep == 4) _buildHPatternOverlay(),
              // Manual Torch Control
              Positioned(
                bottom: 20,
                right: 40,
                child: FloatingActionButton.small(
                  onPressed: _toggleTorch,
                  backgroundColor: _isTorchOn ? Colors.yellow : Colors.grey[800],
                  child: Icon(
                    _isTorchOn ? Icons.flashlight_on : Icons.flashlight_off,
                    color: _isTorchOn ? Colors.black : Colors.white,
                  ),
                ),
              ),
              // Manual Capture/Record
              Positioned(
                bottom: 20,
                left: 40,
                child: FloatingActionButton.small(
                  onPressed: () => _isRecording ? _stopRecording('manual') : _startRecording(),
                  backgroundColor: _isRecording ? Colors.red : Colors.orange,
                  child: Icon(_isRecording ? Icons.stop : Icons.videocam, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        
        // Captured Images Preview
        if (_capturedImages.isNotEmpty)
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _capturedImages.length,
              itemBuilder: (context, index) {
                return Container(
                  width: 60,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  image: DecorationImage(
                    image: FileImage(File(_capturedImages[index])),
                    fit: BoxFit.cover,
                  ),
                  border: Border.all(color: Colors.white24),
                ),
              );
            },
          ),
        ),
        
        // Current Step Info
        Flexible(
          flex: 2,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.surfaceColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(32),
                topRight: Radius.circular(32),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Step ${_currentStep + 1} of ${_testPhases.length}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _testPhases[_currentStep],
                    style: const TextStyle(
                      color: AppColors.textColor,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ).animate().fadeIn(duration: 300.ms),
                  const SizedBox(height: 16),
                  Text(
                    _getStepInstruction(_currentStep),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _nextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _currentStep == _testPhases.length - 1 ? 'Complete' : 'Next Step',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInstructionItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.orange, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHPatternOverlay() {
    return Stack(
      children: [
        Center(
          child: CustomPaint(
            size: const Size(double.infinity, double.infinity),
            painter: HPatternPainter(),
          ),
        ),
        // Moving target for the patient to follow
        _buildMovingTarget(),
      ],
    );
  }

  Widget _buildMovingTarget() {
    return TweenAnimationBuilder<Offset>(
      duration: const Duration(seconds: 15),
      tween: Tween(begin: const Offset(0, 0), end: const Offset(0, 0)),
      builder: (context, offset, child) {
        // This would be replaced with a more complex H-pattern animation
        return const Center(child: Icon(Icons.circle, color: Colors.yellow, size: 30));
      }
    ).animate().shake(hz: 0.5, offset: const Offset(100, 0), duration: 15.seconds); // Simple H-ish movement
  }

  String _getStepInstruction(int step) {
    switch (step) {
      case 0:
        return 'Align the rear camera with the patient\'s eyes. Observe pupil size. (Manual flash available if needed)';
      case 1:
        return 'Direct Light Reflex: Flashlight should trigger automatically while recording video.';
      case 2:
        return 'Consensual Light Reflex: Observing the non-illuminated eye while recording.';
      case 3:
        return 'Swinging Flashlight Test: Alternating light rapidly while recording video.';
      case 4:
        return 'H-Pattern: Guide the patient to follow the yellow target in an "H" shape while recording.';
      default:
        return '';
    }
  }
}

class HPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final w = size.width;
    final h = size.height;
    final centerX = w / 2;
    final centerY = h / 2;
    final armW = 100.0;
    final armH = 150.0;

    // Draw H pattern
    canvas.drawLine(Offset(centerX - armW, centerY - armH), Offset(centerX - armW, centerY + armH), paint);
    canvas.drawLine(Offset(centerX + armW, centerY - armH), Offset(centerX + armW, centerY + armH), paint);
    canvas.drawLine(Offset(centerX - armW, centerY), Offset(centerX + armW, centerY), paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
