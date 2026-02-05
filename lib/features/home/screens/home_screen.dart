import 'package:flutter/material.dart';
import 'package:vision_test_suite/core/constants/app_colors.dart';
class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverPadding(
            padding: const EdgeInsets.all(24.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildWelcomeSection(),
                const SizedBox(height: 32),
                _buildTestCard(
                  context,
                  title: 'Stereopsis Test',
                  subtitle: 'Depth perception and 3D vision',
                  icon: Icons.threed_rotation,
                  color: AppColors.stereopsisColor,
                  onTap: () => Navigator.pushNamed(context, '/stereopsis'),
                ),
                const SizedBox(height: 16),
                _buildTestCard(
                  context,
                  title: 'Cover Test',
                  subtitle: 'Eye alignment and strabismus',
                  icon: Icons.remove_red_eye_outlined,
                  color: AppColors.coverTestColor,
                  onTap: () => Navigator.pushNamed(context, '/cover-test'),
                ),
                const SizedBox(height: 16),
                _buildTestCard(
                  context,
                  title: 'Visual Field',
                  subtitle: 'Peripheral vision screening',
                  icon: Icons.track_changes,
                  color: AppColors.visualFieldColor,
                  onTap: () => Navigator.pushNamed(context, '/visual-field'),
                ),
                const SizedBox(height: 16),
                _buildTestCard(
                  context,
                  title: 'Eye Hydration',
                  subtitle: 'Blink rate & dry eye screening',
                  icon: Icons.water_drop_outlined,
                  color: Colors.blue,
                  onTap: () => Navigator.pushNamed(context, '/eye-tracker'),
                ),
                const SizedBox(height: 16),
                _buildTestCard(
                  context,
                  title: 'Torchlight Examination',
                  subtitle: 'Pupil & eye movement assessment',
                  icon: Icons.flashlight_on,
                  color: Colors.orange,
                  onTap: () => Navigator.pushNamed(context, '/torchlight'),
                ),
                const SizedBox(height: 16),
                _buildDetailedTestCard(
                  context,
                  title: 'Extraocular Muscle Test',
                  subtitle: 'H or Star pattern tracking for cranial nerve assessment',
                  icon: Icons.radar, // Using radar as placeholder for circular target icon
                  color: AppColors.extraocularMuscleColor,
                  features: [
                    'H-pattern tracking',
                    'Star-pattern tracking',
                    'Cranial nerve III, IV, VI mapping',
                    'Movement restriction detection',
                  ],
                  onTap: () => Navigator.pushNamed(context, '/extraocular-test'),
                ),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.history_rounded, color: AppColors.textSecondary),
          onPressed: () => Navigator.pushNamed(context, '/history'),
        ),
        const SizedBox(width: 12),
      ],
      flexibleSpace: const FlexibleSpaceBar(
        title: Text(
          'Vision Test Suite',
          style: TextStyle(
            color: AppColors.textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        titlePadding: EdgeInsets.only(left: 24, bottom: 16),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Diagnostic Tools',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose a test to begin',
          style: TextStyle(
            color: AppColors.textColor,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedTestCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required List<String> features,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: color.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          color.withOpacity(0.4),
                          color,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: AppColors.textColor,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: AppColors.textSecondary.withOpacity(0.8),
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: color.withOpacity(0.8),
                    size: 28,
                  ),
                ],
              ),
            ),
            Divider(color: Colors.white.withOpacity(0.05), height: 1, thickness: 1),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: features.map((feature) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            color: color,
                            size: 14,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          feature,
                          style: TextStyle(
                            color: AppColors.textSecondary.withOpacity(0.9),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: color,
                size: 32,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}
