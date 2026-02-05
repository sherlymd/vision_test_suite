import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vision_test_suite/core/constants/app_colors.dart';
import 'package:vision_test_suite/data/providers/extraocular_muscle_provider.dart';
import 'dart:math' as math;

class ExtraocularMuscleTestScreen extends StatefulWidget {
  const ExtraocularMuscleTestScreen({Key? key}) : super(key: key);

  @override
  State<ExtraocularMuscleTestScreen> createState() => _ExtraocularMuscleTestScreenState();
}

class _ExtraocularMuscleTestScreenState extends State<ExtraocularMuscleTestScreen> with TickerProviderStateMixin {
  CameraController? _controller;
  bool _isInitialized = false;
  late AnimationController _targetController;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _targetController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    );
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final backCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      backCamera,
      ResolutionPreset.high,
      enableAudio: true,
    );

    try {
      await _controller!.initialize();
      if (mounted) {
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      debugPrint('Camera error: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ExtraocularMuscleProvider(),
      child: Consumer<ExtraocularMuscleProvider>(
        builder: (context, provider, child) {
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            appBar: AppBar(
              title: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Extraocular Muscle Test', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
            body: LayoutBuilder(
              builder: (context, constraints) {
                return _buildResponsiveBody(context, provider, constraints);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildResponsiveBody(BuildContext context, ExtraocularMuscleProvider provider, BoxConstraints constraints) {
    if (!_isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.currentPhase == EOMTestPhase.preparation) {
      return _buildPrepScreen(provider, constraints);
    }

    return _buildTestInterface(provider, constraints);
  }

  Widget _buildPrepScreen(ExtraocularMuscleProvider provider, BoxConstraints constraints) {
    bool isSmallScreen = constraints.maxHeight < 600;

    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white24),
                ),
                clipBehavior: Clip.antiAlias,
                child: CameraPreview(_controller!),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Test Alignment',
              style: TextStyle(
                fontSize: isSmallScreen ? 20 : 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: provider.isAligned ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    provider.isAligned ? Icons.check_circle : Icons.warning,
                    color: provider.isAligned ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    provider.isAligned ? 'Device Correctly Aligned' : 'Keep Device Vertical',
                    style: TextStyle(
                      color: provider.isAligned ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildInfoCard('Follow the orange target as it moves. Try to keep your head still and move only your eyes.'),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: provider.isAligned ? () => provider.startTest() : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.extraocularMuscleColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Start Test', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestInterface(ExtraocularMuscleProvider provider, BoxConstraints constraints) {
    return Stack(
      children: [
        Positioned.fill(child: CameraPreview(_controller!)),
        Positioned.fill(child: Container(color: Colors.black38)),
        
        // Target Layer
        if (provider.currentPhase == EOMTestPhase.hPattern) _buildHPattern(constraints),
        if (provider.currentPhase == EOMTestPhase.starPattern) _buildStarPattern(constraints),
        if (provider.currentPhase == EOMTestPhase.gazeHold) _buildGazeHold(constraints),

        // Controls
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _getPhaseTitle(provider.currentPhase),
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    if (provider.currentPhase == EOMTestPhase.complete) {
                      Navigator.pop(context);
                    } else {
                      provider.nextPhase();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white24,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: StadiumBorder(),
                  ),
                  child: Text(
                    provider.currentPhase == EOMTestPhase.gazeHold ? 'Finish' : 'Next Phase',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _getPhaseTitle(EOMTestPhase phase) {
    switch (phase) {
      case EOMTestPhase.hPattern: return 'H-Pattern Tracking';
      case EOMTestPhase.starPattern: return 'Star-Pattern Tracking';
      case EOMTestPhase.gazeHold: return 'Extreme Gaze Hold';
      default: return 'Test Complete';
    }
  }

  Widget _buildHPattern(BoxConstraints c) {
    return AnimatedBuilder(
      animation: _targetController..repeat(),
      builder: (context, child) {
        double t = _targetController.value;
        // Logic for H-pattern movement
        double x = 0.5;
        double y = 0.5;
        
        if (t < 0.2) { // Left vertical up
          x = 0.2; y = 0.8 - (t / 0.2) * 0.6;
        } else if (t < 0.4) { // Left vertical down
          x = 0.2; y = 0.2 + ((t - 0.2) / 0.2) * 0.6;
        } else if (t < 0.5) { // Cross to middle
          x = 0.2 + ((t - 0.4) / 0.1) * 0.3; y = 0.5;
        } else if (t < 0.6) { // Cross to right
          x = 0.5 + ((t - 0.5) / 0.1) * 0.3; y = 0.5;
        } else if (t < 0.8) { // Right vertical up
          x = 0.8; y = 0.5 + ((t - 0.6) / 0.2) * 0.3;
        } else { // Right vertical down
          x = 0.8; y = 0.8 - ((t - 0.8) / 0.2) * 0.6;
        }

        return _buildMovingTarget(x * c.maxWidth, y * c.maxHeight);
      },
    );
  }

  Widget _buildStarPattern(BoxConstraints c) {
     return AnimatedBuilder(
      animation: _targetController..repeat(),
      builder: (context, child) {
        double t = _targetController.value;
        double angle = t * 2 * math.pi * 2;
        double radius = math.min(c.maxWidth, c.maxHeight) * 0.3 * (0.5 + 0.5 * math.sin(t * math.pi * 5));
        
        double x = c.maxWidth / 2 + math.cos(angle) * radius;
        double y = c.maxHeight / 2 + math.sin(angle) * radius;

        return _buildMovingTarget(x, y);
      },
    );
  }

  Widget _buildGazeHold(BoxConstraints c) {
    return Center(
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.orange,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.5), blurRadius: 20, spreadRadius: 10)],
        ),
      ).animate(onPlay: (c) => c.repeat()).scale(begin: Offset(1,1), end: Offset(1.5,1.5), duration: 1.seconds).then().scale(begin: Offset(1.5,1.5), end: Offset(1,1)),
    );
  }

  Widget _buildMovingTarget(double x, double y) {
    return Positioned(
      left: x - 15,
      top: y - 15,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.orange,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.5), blurRadius: 15, spreadRadius: 5)],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.blue),
          const SizedBox(width: 16),
          Expanded(child: Text(text, style: const TextStyle(color: AppColors.textSecondary))),
        ],
      ),
    );
  }
}
