import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vision_test_suite/core/constants/app_colors.dart';
import 'package:vision_test_suite/data/providers/eye_tracker_provider.dart';
import 'package:vision_test_suite/features/eye_tracker/screens/eye_tracker_result_screen.dart';

class EyeTrackerScreen extends StatefulWidget {
  const EyeTrackerScreen({Key? key}) : super(key: key);

  @override
  State<EyeTrackerScreen> createState() => _EyeTrackerScreenState();
}

class _EyeTrackerScreenState extends State<EyeTrackerScreen> {
  CameraController? _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      frontCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      if (mounted) {
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      debugPrint('Camera initialization error: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => EyeTrackerProvider(),
      child: Consumer<EyeTrackerProvider>(
        builder: (context, provider, child) {
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            appBar: AppBar(
              title: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Eye Tracker (Reading Mode)', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              elevation: 0,
              backgroundColor: Colors.transparent,
              actions: [
                if (provider.isTestRunning)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: _buildBlinkCounter(provider),
                    ),
                  ),
                // Debug mode toggle
                IconButton(
                  icon: Icon(
                    provider.debugMode ? Icons.bug_report : Icons.bug_report_outlined,
                    color: provider.debugMode ? Colors.orange : Colors.grey,
                  ),
                  onPressed: provider.toggleDebugMode,
                  tooltip: 'Toggle Debug Mode',
                ),
              ],
            ),
            body: _buildBody(provider),
          );
        },
      ),
    );
  }

  Widget _buildBody(EyeTrackerProvider provider) {
    if (!_isInitialized) {
      return const Center(child: CircularProgressIndicator(color: Colors.blue));
    }

    if (!provider.isTestRunning) {
      return _buildStartScreen(provider);
    }

    return _buildTestScreen(provider);
  }

  Widget _buildStartScreen(EyeTrackerProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.remove_red_eye, size: 80, color: Colors.blue),
          ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 32),
          const Text(
            'Dry Eye Assessment',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textColor),
          ),
          const SizedBox(height: 16),
          const Text(
            'During this test, you will read a short article about eye health. The app will use your front camera to monitor your blink rate and eye hydration levels.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 48),
          _buildInstructionItem(Icons.face, 'Position your face clearly in front of the screen.'),
          _buildInstructionItem(Icons.light_mode, 'Ensure you have good lighting.'),
          _buildInstructionItem(Icons.auto_stories, 'Read the text at your normal pace.'),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => provider.startTest(_controller!),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Begin Reading', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 24),
          const SizedBox(width: 16),
          Expanded(child: Text(text, style: const TextStyle(color: AppColors.textSecondary))),
        ],
      ),
    );
  }

  Widget _buildTestScreen(EyeTrackerProvider provider) {
    return Column(
      children: [
        // Hidden/Small camera preview just to ensure user is in frame
        SizedBox(
          height: 120,
          child: Stack(
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(60),
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: CameraPreview(_controller!),
                  ),
                ),
              ),
              Center(
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blue.withValues(alpha: 0.5), width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.0),
          child: Text(
            'Keep reading while we track your eye health...',
            style: TextStyle(color: Colors.blue, fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ).animate(onPlay: (controller) => controller.repeat()).fadeIn(duration: 1000.ms).fadeOut(delay: 1000.ms, duration: 1000.ms),
        const SizedBox(height: 24),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surfaceColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: LayoutBuilder(
              builder: (context, c) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: c.maxHeight),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider.readingContent[0],
                          style: TextStyle(
                            fontSize: c.maxWidth < 300 ? 18 : 22, 
                            fontWeight: FontWeight.bold, 
                            color: AppColors.textColor
                          ),
                        ),
                        const SizedBox(height: 20),
                        ...provider.readingContent.skip(1).map((para) => Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Text(
                            para,
                            style: TextStyle(
                              fontSize: c.maxWidth < 300 ? 15 : 18, 
                              color: AppColors.textSecondary, 
                              height: 1.6
                            ),
                          ),
                        )),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        _buildControls(provider),
        // Debug mode overlay
        if (provider.debugMode) _buildDebugOverlay(provider),
      ],
    );
  }

  Widget _buildBlinkCounter(EyeTrackerProvider provider) {
    bool recentBlink = provider.timeSinceLastBlink < 500;
    double blinkRate = provider.blinkRate;
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Blink indicator
        Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: recentBlink ? Colors.green : Colors.grey.withValues(alpha: 0.3),
            boxShadow: recentBlink
                ? [
                    BoxShadow(
                      color: Colors.green.withValues(alpha: 0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                    )
                  ]
                : null,
          ),
        )
          .animate(
            target: recentBlink ? 1 : 0,
          )
          .scale(duration: 200.ms),
        // Counter
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.flash_on, color: Colors.blue, size: 16),
              const SizedBox(width: 4),
              Text(
                '${provider.blinkCount}',
                style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Text(
                ' (${provider.currentBPM.toStringAsFixed(0)} BPM)',
                style: TextStyle(color: Colors.blue.withValues(alpha: 0.7), fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControls(EyeTrackerProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () async {
                await provider.stopTest();
                if (mounted && provider.finalResult != null) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EyeTrackerResultScreen(result: provider.finalResult!),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Finish Reading', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebugOverlay(EyeTrackerProvider provider) {
    return Positioned(
      bottom: 100,
      left: 20,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.orange, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🐛 Debug Mode',
              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Text(
              'Face Detected: ${provider.faceDetected ? "YES" : "NO"}',
              style: TextStyle(color: provider.faceDetected ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 11),
            ),
            const SizedBox(height: 4),
            Text(
              'L EAR: ${provider.currentLeftEAR.toStringAsFixed(3)} | Prob: ${provider.currentLeftProb.toStringAsFixed(2)}',
              style: TextStyle(
                color: (provider.currentLeftEAR < 0.20 || provider.currentLeftProb < 0.35) ? Colors.red : Colors.green,
                fontSize: 10,
                fontFamily: 'monospace',
              ),
            ),
            Text(
              'R EAR: ${provider.currentRightEAR.toStringAsFixed(3)} | Prob: ${provider.currentRightProb.toStringAsFixed(2)}',
              style: TextStyle(
                color: (provider.currentRightEAR < 0.20 || provider.currentRightProb < 0.35) ? Colors.red : Colors.green,
                fontSize: 10,
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Binks: ${provider.blinkCount} | BPM: ${provider.currentBPM.toStringAsFixed(1)}',
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
            Text(
              'Orient: ${provider.sensorOrientation}°',
              style: const TextStyle(color: Colors.white70, fontSize: 9),
            ),
            const SizedBox(height: 4),
            Container(
              width: 150,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: ((provider.currentLeftProb + provider.currentRightProb) / 2.0).clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
