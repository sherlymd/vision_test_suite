import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vision_test_suite/core/constants/app_colors.dart';
import 'package:vision_test_suite/data/providers/visual_field_provider.dart';
import 'package:vision_test_suite/data/models/visual_field_model.dart';

class VisualFieldResultScreen extends StatelessWidget {
  const VisualFieldResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // We expect the provider to already have the test data
    final provider = Provider.of<VisualFieldProvider>(context, listen: false);
    final sensitivity = provider.getQuadrantResults();
    final interpretation = provider.getInterpretation();
    final accuracy = (provider.detectedCount / provider.totalCount * 100).toInt();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text('Visual Field Analysis'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryHeader(accuracy),
              const SizedBox(height: 32),
              const Text(
                'Sensitivity Mapping',
                style: TextStyle(color: AppColors.textColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildVisualFieldGraph(provider.results),
              const SizedBox(height: 32),
              const Text(
                'Clinical Interpretation',
                style: TextStyle(color: AppColors.textColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildInterpretationCard(interpretation),
              const SizedBox(height: 32),
              _buildQuadrantBreakdown(sensitivity),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.visualFieldColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Complete Assessment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'This is a screening simulation. Consult an ophthalmologist for a comprehensive visual field examination (e.g., Humphrey Field Analyzer).',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white24, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryHeader(int accuracy) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.visualFieldColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.analytics_outlined, color: AppColors.visualFieldColor, size: 32),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Overall Detection', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                const SizedBox(height: 4),
                Text('$accuracy%', style: const TextStyle(color: AppColors.textColor, fontSize: 32, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          _getStatusBadge(accuracy),
        ],
      ),
    ).animate().fadeIn().slideX(begin: -0.1);
  }

  Widget _getStatusBadge(int accuracy) {
    String label = accuracy > 85 ? 'NORMAL' : accuracy > 60 ? 'MILD LOSS' : 'DEFICIT';
    Color color = accuracy > 85 ? Colors.green : accuracy > 60 ? Colors.orange : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
    );
  }

  Widget _buildVisualFieldGraph(List<Stimulus> results) {
    return AspectRatio(
      aspectRatio: 1.2,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white10),
        ),
      child: Stack(
        children: [
          // Grid lines
          Center(
            child: CustomPaint(
              size: Size.infinite,
              painter: GridPainter(),
            ),
          ),
          // Crosshair
          const Center(
            child: Icon(Icons.add, color: Colors.white12, size: 30),
          ),
          // Stimuli markers
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: results.map((s) {
                  return Positioned(
                    left: s.position.dx * constraints.maxWidth - 5,
                    top: s.position.dy * constraints.maxHeight - 5,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: s.isDetected ? Colors.green.withValues(alpha: 0.6) : Colors.red,
                        boxShadow: [
                          if (!s.isDetected)
                            const BoxShadow(color: Colors.redAccent, blurRadius: 8, spreadRadius: 1),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          // Legend
          Positioned(
            bottom: 16,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _legendItem('Detected', Colors.green),
                const SizedBox(height: 4),
                _legendItem('Defect Area', Colors.red),
              ],
            ),
          ),
        ],
      ),
    ),
    ).animate().fadeIn();
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
        const SizedBox(width: 8),
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      ],
    );
  }

  Widget _buildInterpretationCard(String interpretation) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.visualFieldColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.visualFieldColor.withValues(alpha: 0.2)),
      ),
      child: Text(
        interpretation,
        style: const TextStyle(color: AppColors.textColor, fontSize: 15, height: 1.6),
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildQuadrantBreakdown(Map<VisualFieldQuadrant, double> results) {
    return Column(
      children: [
        Row(
          children: [
            _quadrantCard(VisualFieldQuadrant.topLeft.label, results[VisualFieldQuadrant.topLeft] ?? 0),
            const SizedBox(width: 12),
            _quadrantCard(VisualFieldQuadrant.topRight.label, results[VisualFieldQuadrant.topRight] ?? 0),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _quadrantCard(VisualFieldQuadrant.bottomLeft.label, results[VisualFieldQuadrant.bottomLeft] ?? 0),
            const SizedBox(width: 12),
            _quadrantCard(VisualFieldQuadrant.bottomRight.label, results[VisualFieldQuadrant.bottomRight] ?? 0),
          ],
        ),
      ],
    );
  }

  Widget _quadrantCard(String label, double score) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, letterSpacing: 0.5)),
            const SizedBox(height: 8),
            Text(
              '${(score * 100).toInt()}%',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textColor),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: score,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(
                score > 0.8 ? Colors.green : score > 0.5 ? Colors.orange : Colors.red,
              ),
              minHeight: 2,
            ),
          ],
        ),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 1; i < 4; i++) {
      double dx = size.width * (i / 4);
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), paint);
      double dy = size.height * (i / 4);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
