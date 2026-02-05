import 'package:flutter/material.dart';
import 'package:vision_test_suite/core/constants/app_colors.dart';
import 'package:vision_test_suite/data/models/cover_test_model.dart';
import 'package:flutter_animate/flutter_animate.dart';

class CoverTestResultScreen extends StatelessWidget {
  final CoverTestResult result;

  const CoverTestResultScreen({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text('Test Results'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOverallStatus(),
            const SizedBox(height: 32),
            _buildEyeStatus('Right Eye', result.rightEyeStatus),
            const SizedBox(height: 16),
            _buildEyeStatus('Left Eye', result.leftEyeStatus),
            const SizedBox(height: 32),
            _buildObservationHistory(),
            const SizedBox(height: 48),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildOverallStatus() {
    final hasDeviation = result.hasDeviation;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: hasDeviation ? AppColors.error.withOpacity(0.1) : AppColors.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hasDeviation ? AppColors.error : AppColors.success,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Icon(
            hasDeviation ? Icons.warning_rounded : Icons.check_circle_rounded,
            color: hasDeviation ? AppColors.error : AppColors.success,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            hasDeviation ? 'Deviation Detected' : 'No Significant Deviation',
            style: TextStyle(
              color: AppColors.textColor,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasDeviation 
              ? 'Our simulation detected some ocular misalignment.' 
              : 'Your eye alignment appears normal in this screening.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildEyeStatus(String eye, AlignmentStatus status) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.remove_red_eye, color: AppColors.primaryColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eye,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  status.label,
                  style: TextStyle(
                    color: AppColors.textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  status.description,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().slideX(begin: eye == 'Right Eye' ? -0.1 : 0.1);
  }

  Widget _buildObservationHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Detailed Observations',
          style: TextStyle(
            color: AppColors.textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...result.observations.map((obs) => Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceColor.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              children: [
                Icon(
                  obs.movement == EyeMovement.none ? Icons.check : Icons.visibility_outlined,
                  size: 16,
                  color: obs.movement == EyeMovement.none ? AppColors.success : AppColors.coverTestColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${obs.phase}: ${obs.movement.label} in ${obs.eye} Eye',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('Return Home', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () {
            // Logic to consult a professional or see more info
          },
          child: const Text(
            'Why is this test important?',
            style: TextStyle(color: AppColors.primaryColor),
          ),
        ),
      ],
    );
  }
}
