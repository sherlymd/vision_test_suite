import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vision_test_suite/core/constants/app_colors.dart';
import 'package:vision_test_suite/data/models/eye_tracker_model.dart';

class EyeTrackerResultScreen extends StatelessWidget {
  final EyeTrackerResult result;

  const EyeTrackerResultScreen({Key? key, required this.result}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text('Eye Health Report'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusHeader(),
            const SizedBox(height: 32),
            _buildMetricGrid(),
            const SizedBox(height: 32),
            _buildAnalysisSection(),
            const SizedBox(height: 32),
            _buildRecommendationsSection(),
            const SizedBox(height: 48),
            _buildActionButtons(context),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader() {
    Color statusColor = result.status == EyeStatus.normal 
        ? Colors.green 
        : result.status == EyeStatus.suspicious ? Colors.orange : Colors.red;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              result.status == EyeStatus.normal ? Icons.check_circle : Icons.warning_rounded,
              color: statusColor,
              size: 40,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.status.label,
                  style: TextStyle(color: statusColor, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  result.status.description,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideX(begin: -0.1);
  }

  Widget _buildMetricGrid() {
    return LayoutBuilder(
      builder: (context, c) {
        final crossAxisCount = c.maxWidth < 600 ? 2 : 4;
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: c.maxWidth < 300 ? 1.2 : 1.5,
          children: [
            _metricTile('Blink Rate', '${result.averageBlinksPerMinute.toStringAsFixed(1)} /min', Icons.flash_on, Colors.blue),
            _metricTile('Total Blinks', '${result.blinkCount}', Icons.remove_red_eye, Colors.purple),
            _metricTile('Brightness', '${(result.screenBrightness * 100).toInt()}%', Icons.brightness_6, Colors.orange),
            _metricTile('Test Time', '${result.totalScreenTime.inSeconds}s', Icons.timer, Colors.teal),
          ],
        );
      },
    );
  }

  Widget _metricTile(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(color: AppColors.textColor, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ).animate().fadeIn().scale(delay: 200.ms);
  }

  Widget _buildAnalysisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Blink Rate Analysis',
          style: TextStyle(color: AppColors.textColor, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              _buildRateBar('Your Rate', result.averageBlinksPerMinute, 25, Colors.blue),
              const SizedBox(height: 16),
              _buildRateBar('Normal Rate', 18, 25, Colors.green),
              const SizedBox(height: 24),
              Text(
                result.status == EyeStatus.normal 
                  ? "Your blink rate is within the healthy range. Your eyes are maintaining good hydration while using the device."
                  : "Your blink rate is lower than recommended. Staring at screens for long periods causes you to blink less, leading to dryness.",
                style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRateBar(String label, double rate, double max, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            Text('${rate.toStringAsFixed(1)} bpm', style: const TextStyle(color: AppColors.textColor, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (rate / max).clamp(0, 1),
            backgroundColor: Colors.white10,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Personalized Advice',
          style: TextStyle(color: AppColors.textColor, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ...result.recommendations.map((rec) => Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.blue, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  rec,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.4),
                ),
              ),
            ],
          ),
        )),
      ],
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildActionButtons(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 300) {
          return Column(
            children: [
              _buildActionButton(context, 'Retest', isOutlined: true),
              const SizedBox(height: 12),
              _buildActionButton(context, 'Done'),
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: _buildActionButton(context, 'Retest', isOutlined: true)),
            const SizedBox(width: 16),
            Expanded(child: _buildActionButton(context, 'Done')),
          ],
        );
      },
    );
  }

  Widget _buildActionButton(BuildContext context, String label, {bool isOutlined = false}) {
    if (isOutlined) {
      return OutlinedButton(
        onPressed: () => Navigator.pop(context),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.white24),
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(label, style: const TextStyle(color: AppColors.textColor)),
      );
    }
    return ElevatedButton(
      onPressed: () => Navigator.pop(context),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }
}
