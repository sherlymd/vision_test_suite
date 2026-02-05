import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vision_test_suite/core/constants/app_colors.dart';
import 'package:vision_test_suite/core/services/database_service.dart';
import 'package:vision_test_suite/data/models/stereopsis_model.dart';
import 'package:vision_test_suite/data/models/cover_test_model.dart';
import 'package:vision_test_suite/data/models/visual_field_model.dart';

class TestHistoryScreen extends StatelessWidget {
  const TestHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final databaseService = DatabaseService();
    // Assuming a test user ID for now
    const userId = 'demo_user';

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Test History'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Stereopsis'),
              Tab(text: 'Cover Test'),
              Tab(text: 'Visual Field'),
            ],
            indicatorColor: AppColors.primaryColor,
            labelColor: AppColors.textColor,
            unselectedLabelColor: AppColors.textSecondary,
          ),
        ),
        body: TabBarView(
          children: [
            _buildStereopsisHistory(databaseService, userId),
            _buildCoverTestHistory(databaseService, userId),
            _buildVisualFieldHistory(databaseService, userId),
          ],
        ),
      ),
    );
  }

  Widget _buildStereopsisHistory(DatabaseService service, String userId) {
    return StreamBuilder<List<StereopsisTestResult>>(
      stream: service.getStereopsisResults(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState('No stereopsis records found');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final result = snapshot.data![index];
            return _buildResultCard(
              title: 'Grade: ${result.grade.label}',
              subtitle: 'Score: ${result.score}/${result.totalRounds}',
              date: result.date,
              color: AppColors.stereopsisColor,
              onTap: () {}, // Detail view can be added later
            );
          },
        );
      },
    );
  }

  Widget _buildCoverTestHistory(DatabaseService service, String userId) {
    return StreamBuilder<List<CoverTestResult>>(
      stream: service.getCoverTestResults(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState('No cover test records found');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final result = snapshot.data![index];
            return _buildResultCard(
              title: result.hasDeviation ? 'Deviation Detected' : 'Normal Alignment',
              subtitle: 'R: ${result.rightEyeStatus.label} | L: ${result.leftEyeStatus.label}',
              date: result.date,
              color: AppColors.coverTestColor,
              onTap: () {},
            );
          },
        );
      },
    );
  }

  Widget _buildVisualFieldHistory(DatabaseService service, String userId) {
    return StreamBuilder<List<VisualFieldResult>>(
      stream: service.getVisualFieldResults(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState('No visual field records found');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final result = snapshot.data![index];
            return _buildResultCard(
              title: 'Sensitivity: ${(result.overallSensitivity * 100).toInt()}%',
              subtitle: 'Detected ${result.detectedStimuli}/${result.totalStimuli} stimuli',
              date: result.date,
              color: AppColors.visualFieldColor,
              onTap: () {},
            );
          },
        );
      },
    );
  }

  Widget _buildResultCard({
    required String title,
    required String subtitle,
    required DateTime date,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 4,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM dd, yyyy • HH:mm').format(date),
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
        onTap: onTap,
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64, color: Colors.white10),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
