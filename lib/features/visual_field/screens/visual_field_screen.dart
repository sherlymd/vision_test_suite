import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vision_test_suite/core/constants/app_colors.dart';
import 'package:vision_test_suite/data/providers/visual_field_provider.dart';
import 'package:vision_test_suite/data/models/visual_field_model.dart';
import 'visual_field_result_screen.dart';

class VisualFieldScreen extends StatelessWidget {
  const VisualFieldScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VisualFieldProvider(),
      child: Consumer<VisualFieldProvider>(
        builder: (context, provider, child) {
          if (provider.isComplete) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => ChangeNotifierProvider.value(
                    value: provider,
                    child: const VisualFieldResultScreen(),
                  ),
                ),
              );
            });
          }

          return Scaffold(
            appBar: AppBar(
              title: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Visual Field Test', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: _buildBody(context, provider),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, VisualFieldProvider provider) {
    if (provider.isComplete) {
      return const Center(child: CircularProgressIndicator(color: AppColors.visualFieldColor));
    }

    if (!provider.isTestActive) {
      return _buildStartScreen(provider);
    }

    return Column(
      children: [
        LinearProgressIndicator(
          value: provider.progress,
          backgroundColor: Colors.white.withValues(alpha: 0.1),
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.visualFieldColor),
        ),
        Flexible(
          flex: 3,
          child: _buildStimulusGrid(provider),
        ),
        Flexible(
          flex: 1,
          child: _buildResponseArea(provider),
        ),
      ],
    );
  }

  Widget _buildStartScreen(VisualFieldProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.track_changes, size: 80, color: AppColors.visualFieldColor),
          const SizedBox(height: 32),
          const Text(
            'Peripheral Vision Test',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textColor),
          ),
          const SizedBox(height: 16),
          const Text(
            'Keep your eyes fixed on the center crosshair. Tap the button immediately when you see a faint dot appear in your peripheral vision.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => provider.startTest(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.visualFieldColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Start Test', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStimulusGrid(VisualFieldProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            // Grid lines
            Center(
              child: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                ),
                child: CustomPaint(painter: GridPainter()),
              ),
            ),
            // Center crosshair
            const Center(
              child: Icon(Icons.add, color: Colors.white38, size: 40),
            ),
            // Active Stimulus
            if (provider.activeStimulus != null)
              _buildStimulus(provider.activeStimulus!, constraints),
          ],
        );
      },
    );
  }

  Widget _buildStimulus(Stimulus stimulus, BoxConstraints constraints) {
    return Positioned(
      left: stimulus.position.dx * constraints.maxWidth - 4, // center the 8px dot
      top: stimulus.position.dy * constraints.maxHeight - 4, // center the 8px dot
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: stimulus.intensity),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.white.withValues(alpha: stimulus.intensity * 0.3),
              blurRadius: 6,
              spreadRadius: 1,
            ),
          ],
        ),
      ).animate().fadeIn(duration: 100.ms).fadeOut(delay: 400.ms, duration: 100.ms),
    );
  }

  Widget _buildResponseArea(VisualFieldProvider provider) {
    return GestureDetector(
      onTapDown: (_) => provider.recordDetection(),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.visualFieldColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.visualFieldColor.withValues(alpha: 0.3), width: 2),
        ),
        child: const Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.touch_app, size: 36, color: AppColors.visualFieldColor),
                SizedBox(height: 8),
                Text(
                  'TAP HERE WHEN YOU SEE A DOT',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.visualFieldColor,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
