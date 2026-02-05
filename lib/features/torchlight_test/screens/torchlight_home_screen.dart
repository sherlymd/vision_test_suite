import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vision_test_suite/core/constants/app_colors.dart';
import 'package:vision_test_suite/features/torchlight_test/screens/pupillary_exam_screen.dart';

class TorchlightHomeScreen extends StatelessWidget {
  const TorchlightHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Torchlight Examination'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFA726), Color(0xFFFB8C00)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.flashlight_on,
                      size: 48,
                      color: Colors.white,
                    ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                    const SizedBox(height: 16),
                    const Text(
                      'Clinical Eye Examination',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Professional assessment of pupillary reflexes and eye muscle function',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Test Selection Cards
              _TestSelectionCard(
                title: 'Pupillary Examination',
                subtitle: 'Assess pupil size, shape, and light reflexes',
                icon: Icons.visibility,
                gradient: [const Color(0xFF667EEA), const Color(0xFF764BA2)],
                features: const [
                  'Pupil size measurement',
                  'Direct & consensual light reflex',
                  'RAPD (Marcus Gunn) detection',
                  'Anisocoria assessment',
                ],
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PupillaryExamScreen(),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 20),
              
              _TestSelectionCard(
                title: 'Extraocular Muscle Test',
                subtitle: 'H or Star pattern tracking for cranial nerve assessment',
                icon: Icons.track_changes,
                gradient: [const Color(0xFFf093fb), const Color(0xFFf5576c)],
                features: const [
                  'H-pattern tracking',
                  'Star-pattern tracking',
                  'Cranial nerve III, IV, VI mapping',
                  'Movement restriction detection',
                ],
                onTap: () {
                  // TODO: Navigate to extraocular exam screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Extraocular muscle test - Coming soon!')),
                  );
                },
              ),
              
              const SizedBox(height: 32),
              
              // Safety Information
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3CD),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFC107), width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.warning_amber, color: Color(0xFF856404)),
                        const SizedBox(width: 8),
                        const Text(
                          'Important Safety Information',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF856404),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildSafetyItem('Bright flashlight may cause temporary discomfort'),
                    _buildSafetyItem('Not recommended for photosensitive individuals'),
                    _buildSafetyItem('This is a screening tool, not a medical diagnosis'),
                    _buildSafetyItem('Consult ophthalmologist for abnormal results'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSafetyItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: TextStyle(color: Color(0xFF856404))),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFF856404), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _TestSelectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final List<String> features;
  final VoidCallback onTap;

  const _TestSelectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.features,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: gradient),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: gradient[0],
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            ...features.map((feature) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: gradient[0], size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      feature,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
    );
  }
}
