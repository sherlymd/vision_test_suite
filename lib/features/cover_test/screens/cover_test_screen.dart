import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vision_test_suite/core/constants/app_colors.dart';
import 'package:vision_test_suite/data/providers/cover_test_provider.dart';
import 'package:vision_test_suite/data/models/cover_test_model.dart';
import 'cover_test_result_screen.dart';

class CoverTestScreen extends StatefulWidget {
  const CoverTestScreen({Key? key}) : super(key: key);

  @override
  State<CoverTestScreen> createState() => _CoverTestScreenState();
}

class _CoverTestScreenState extends State<CoverTestScreen> with TickerProviderStateMixin {
  CameraController? _cameraController;
  bool _isFlashOn = false;
  bool _isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    final backCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      backCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _cameraController!.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Camera initialization error: $e');
    }
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;

    try {
      if (_isFlashOn) {
        await _cameraController!.setFlashMode(FlashMode.off);
      } else {
        await _cameraController!.setFlashMode(FlashMode.torch);
      }
      setState(() {
        _isFlashOn = !_isFlashOn;
      });
    } catch (e) {
      debugPrint('Flash toggle error: $e');
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CoverTestProvider(),
      child: Consumer<CoverTestProvider>(
        builder: (context, provider, child) {
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            appBar: AppBar(
              title: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Cover-Uncover Test', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
              actions: [
                if (provider.currentStep != CoverTestStep.instructions && provider.currentStep != CoverTestStep.result)
                  IconButton(
                    icon: Icon(_isFlashOn ? Icons.flash_on : Icons.flash_off, color: AppColors.coverTestColor),
                    onPressed: _toggleFlash,
                  ),
              ],
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textColor),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: SafeArea(
              child: _buildCurrentState(provider),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgressIndicator(CoverTestProvider provider) {
    if (provider.currentStep == CoverTestStep.instructions || provider.currentStep == CoverTestStep.result) {
      return const SizedBox.shrink();
    }

    double progress = (provider.observations.length) / 4;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Assessment in Progress',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(color: AppColors.primaryColor, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white10,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
              minHeight: 6,
            ),
          ),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildCurrentState(CoverTestProvider provider) {
    switch (provider.currentStep) {
      case CoverTestStep.instructions:
        return _buildInstructions(provider);
      case CoverTestStep.result:
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final result = provider.calculateResult();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => CoverTestResultScreen(result: result)),
          );
        });
        return const Center(child: CircularProgressIndicator(color: AppColors.primaryColor));
      default:
        return _buildTestPhase(provider);
    }
  }

  Widget _buildInstructions(CoverTestProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.coverTestColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.info_outline, color: AppColors.coverTestColor),
          ),
          const SizedBox(height: 24),
          const Text(
            'How to perform this test',
            style: TextStyle(color: AppColors.textColor, fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _instructionItem(Icons.camera_alt_outlined, 'The back camera will be used to observe the patient\'s eyes.'),
          _instructionItem(Icons.flash_on_outlined, 'Use the flash icon in the top right if more light is needed.'),
          _instructionItem(Icons.visibility_outlined, 'Observe the movement of either the covered or uncovered eye as guided.'),
          _instructionItem(Icons.touch_app_outlined, 'Record your clinical observation after each step.'),
          const Flexible(child: SizedBox(height: 24)),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: provider.startTest,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Start Assessment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
    );
  }

  Widget _instructionItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestPhase(CoverTestProvider provider) {
    String instruction = '';
    String eyeToObserve = '';
    bool isRightCovered = false;
    bool isLeftCovered = false;

    switch (provider.currentStep) {
      case CoverTestStep.coverRight:
        instruction = 'Cover the Right Eye';
        eyeToObserve = 'Observe the LEFT Eye for movement';
        isRightCovered = true;
        break;
      case CoverTestStep.uncoverRight:
        instruction = 'Uncover the Right Eye';
        eyeToObserve = 'Observe the RIGHT Eye for movement';
        isRightCovered = false;
        break;
      case CoverTestStep.coverLeft:
        instruction = 'Cover the Left Eye';
        eyeToObserve = 'Observe the RIGHT Eye for movement';
        isLeftCovered = true;
        break;
      case CoverTestStep.uncoverLeft:
        instruction = 'Uncover the Left Eye';
        eyeToObserve = 'Observe the LEFT Eye for movement';
        isLeftCovered = false;
        break;
      default:
        break;
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          _buildProgressIndicator(provider),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                Text(
                  instruction,
                  style: const TextStyle(color: AppColors.textColor, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  eyeToObserve,
                  style: const TextStyle(color: AppColors.coverTestColor, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AspectRatio(
            aspectRatio: 3/4,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_isCameraInitialized && _cameraController != null)
                      CameraPreview(_cameraController!)
                    else
                      const Center(child: CircularProgressIndicator(color: AppColors.primaryColor)),
                    
                    // Overlay to guide eye alignment
                    _buildEyeAlignmentOverlay(isLeftCovered, isRightCovered),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const Text(
                  'What movement did you observe?',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                ),
                const SizedBox(height: 16),
                _buildMovementOptions(provider),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildEyeAlignmentOverlay(bool leftCovered, bool rightCovered) {
    return Stack(
      children: [
        // Semi-transparent overlay with eye holes
        ColorFiltered(
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.5),
            BlendMode.srcOut,
          ),
          child: Stack(
            children: [
              Container(decoration: const BoxDecoration(color: Colors.black)),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _eyeHole(), // Patient's Right Eye (Left side of screen)
                    const SizedBox(width: 40),
                    _eyeHole(), // Patient's Left Eye (Right side of screen)
                  ],
                ),
              ),
            ],
          ),
        ),
        // Indicators for which eye is covered
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _eyeStatusIndicator('Right', rightCovered), // Patient's perspective
              const SizedBox(width: 40),
              _eyeStatusIndicator('Left', leftCovered),  // Patient's perspective
            ],
          ),
        ),
      ],
    );
  }

  Widget _eyeHole() {
    return Container(
      width: 100,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
    );
  }

  Widget _eyeStatusIndicator(String label, bool isCovered) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 100,
          height: 60,
          decoration: BoxDecoration(
            border: Border.all(
              color: isCovered ? AppColors.coverTestColor : Colors.white24,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(30),
            color: isCovered ? AppColors.coverTestColor.withOpacity(0.3) : Colors.transparent,
          ),
          child: isCovered
              ? const Icon(Icons.visibility_off, color: AppColors.coverTestColor)
              : null,
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isCovered ? AppColors.coverTestColor : Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildMovementOptions(CoverTestProvider provider) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: EyeMovement.values.map((movement) {
        return InkWell(
          onTap: () => provider.recordObservation(movement),
          borderRadius: BorderRadius.circular(12),
          child: LayoutBuilder(
            builder: (context, c) {
              return Container(
                width: (c.maxWidth - 12) / 2,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _getMovementIcon(movement),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        movement.label,
                        style: const TextStyle(color: AppColors.textColor, fontSize: 13, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _getMovementIcon(EyeMovement movement) {
    IconData icon;
    switch (movement) {
      case EyeMovement.none: icon = Icons.block; break;
      case EyeMovement.inward: icon = Icons.arrow_back; break;
      case EyeMovement.outward: icon = Icons.arrow_forward; break;
      case EyeMovement.upward: icon = Icons.arrow_upward; break;
      case EyeMovement.downward: icon = Icons.arrow_downward; break;
    }
    return Icon(icon, color: AppColors.primaryColor, size: 18);
  }
}
