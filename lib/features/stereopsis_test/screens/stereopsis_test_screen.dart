import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vision_test_suite/core/constants/app_colors.dart';
import 'package:vision_test_suite/data/providers/stereopsis_provider.dart';
import 'package:vision_test_suite/data/models/stereopsis_model.dart';
 // lib/features/stereopsis_test/screens/stereopsis_test_screen.dart

import 'package:flutter/material.dart';
import 'dart:math';

class StereopsisTestScreen extends StatefulWidget {
  const StereopsisTestScreen({Key? key}) : super(key: key);

  @override
  State<StereopsisTestScreen> createState() => _StereopsisTestScreenState();
}

class _StereopsisTestScreenState extends State<StereopsisTestScreen> {
  bool _testStarted = false;
  int _correctIndex = 0;

  @override
  void initState() {
    super.initState();
    _generateTest();
  }

  void _generateTest() {
    setState(() {
      _correctIndex = Random().nextInt(4);
    });
  }

  void _startTest() {
    setState(() {
      _testStarted = true;
    });
  }

  void _checkAnswer(BuildContext context, int selectedIndex) {
    final provider = Provider.of<StereopsisProvider>(context, listen: false);
    
    // Check if the answer is correct for the current round
    bool isCorrect = selectedIndex == _correctIndex;
    provider.submitAnswer(selectedIndex, _correctIndex);

    if (provider.isTestComplete) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => StereopsisResultScreen(
            score: provider.score,
            totalRounds: provider.totalRounds,
            grade: provider.getResultGrade(),
          ),
        ),
      );
    } else {
      // Generate next round
      _generateTest();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isCorrect ? 'Correct! Next round...' : 'Next round...'),
          duration: const Duration(milliseconds: 500),
          backgroundColor: isCorrect ? Colors.green : Colors.orange,
        ),
      );
    }
  }

  void _restartTest() {
    final provider = Provider.of<StereopsisProvider>(context, listen: false);
    provider.reset();
    setState(() {
      _testStarted = false;
      _generateTest();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stereopsis Test'),
        backgroundColor: const Color(0xFF667EEA),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildInstructions(),
                  const SizedBox(height: 20),
                  _buildTestArea(),
                  const SizedBox(height: 20),
                  _buildNote(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            'Stereopsis Test',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Depth Perception Assessment',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(10),
        border: Border(
          left: BorderSide(color: const Color(0xFF667EEA), width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Instructions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF667EEA),
            ),
          ),
          const SizedBox(height: 10),
          _buildInstructionItem(
              '📏 IMPORTANT: Position yourself 40-50cm (arm\'s length) from the screen'),
          _buildInstructionItem(
              '👀 Keep both eyes open and relaxed throughout the test'),
          _buildInstructionItem(
              'This test evaluates your ability to perceive 3D depth using binocular vision'),
          _buildInstructionItem(
              'You will see 4 circles - ONE will appear to "pop out" in 3D'),
          _buildInstructionItem(
              'The 3D circle will have visible red and cyan colors separating from it'),
          _buildInstructionItem(
              'Click on the circle that clearly stands out with depth effect'),
          _buildInstructionItem(
              '✨ Look for the circle with a glowing, three-dimensional appearance'),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 16)),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestArea() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          if (!_testStarted) ...[
            const Text(
              'Ready to test your depth perception?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Make sure you\'re at the optimal viewing distance',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _startTest,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667EEA),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 8,
                shadowColor: const Color(0xFF667EEA).withOpacity(0.5),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.play_arrow, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Start Test',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
              .shimmer(duration: const Duration(seconds: 2))
              .scale(
                duration: const Duration(seconds: 1),
                begin: const Offset(1.0, 1.0),
                end: const Offset(1.05, 1.05),
              ),
          ] else ...[
            Column(
              children: [
                const Text(
                  'Which circle pops out in 3D?',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap the circle that appears to float forward',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            const SizedBox(height: 30),
            Consumer<StereopsisProvider>(
              builder: (context, provider, child) {
                return Column(
                  children: [
                    Text(
                      'Round ${provider.currentRound + 1} of ${provider.totalRounds}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF667EEA),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildCircleGrid(context),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCircleGrid(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 30,
        mainAxisSpacing: 30,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () => _checkAnswer(context, index),
          child: _buildCircle(index == _correctIndex)
              .animate()
              .fadeIn(duration: const Duration(milliseconds: 600), delay: Duration(milliseconds: index * 100))
              .scale(
                duration: const Duration(milliseconds: 400),
                delay: Duration(milliseconds: index * 100),
                begin: const Offset(0.8, 0.8),
                end: const Offset(1.0, 1.0),
              ),
        );
      },
    );
  }

  Widget _buildCircle(bool hasDepth) {
    // Randomize the separation slightly to make it look less robotic
    final double separation = hasDepth ? 8.0 : 1.5;
    
    return Stack(
      alignment: Alignment.center,
      children: [
        // Background depth shadow - improved for better "pop"
        if (hasDepth)
          Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.35),
                  blurRadius: 25,
                  spreadRadius: 2,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
          ),
        
        // Cyan layer (Filter for Right Eye in most anaglyphs)
        Transform.translate(
          offset: Offset(-separation, -separation / 2),
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF00FFFF).withOpacity(hasDepth ? 0.7 : 0.3),
              boxShadow: hasDepth ? [
                BoxShadow(
                  color: const Color(0xFF00FFFF).withOpacity(0.4),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ] : null,
            ),
          ),
        ),
        
        // Red layer (Filter for Left Eye in most anaglyphs)
        Transform.translate(
          offset: Offset(separation, separation / 2),
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFF0000).withOpacity(hasDepth ? 0.7 : 0.3),
              boxShadow: hasDepth ? [
                BoxShadow(
                  color: const Color(0xFFFF0000).withOpacity(0.4),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ] : null,
            ),
          ),
        ),
        
        // Main circle - Semi-transparent to let the colors blend for a 3D effect
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey[800]!.withOpacity(0.85),
            gradient: RadialGradient(
              colors: [
                Colors.grey[400]!,
                Colors.grey[800]!,
                Colors.black,
              ],
              stops: const [0.0, 0.7, 1.0],
              center: const Alignment(-0.35, -0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
        ),
        
        // Specular highlight for 3D realism
        Positioned(
          top: 15,
          left: 15,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white.withOpacity(0.9),
                  Colors.white.withOpacity(0.2),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),
        ),
        
        // Subtle outer border to define the shape
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withOpacity(0.15),
              width: 1,
            ),
          ),
        ),
        
        // Outer glow animation for ONLY the depth circle to help testing
        if (hasDepth)
          Container(
            width: 125,
            height: 125,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF667EEA).withOpacity(0.2),
                width: 2,
              ),
            ),
          )
            .animate(onPlay: (controller) => controller.repeat())
            .shimmer(
              duration: const Duration(seconds: 3),
              color: Colors.white.withOpacity(0.2),
            ),
      ],
    );
  }

  Widget _buildNote() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3CD),
        borderRadius: BorderRadius.circular(5),
        border: const Border(
          left: BorderSide(color: Color(0xFFFFC107), width: 4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Note: ',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF856404),
            ),
          ),
          Expanded(
            child: Text(
              'This is a screening test only. For accurate stereopsis assessment, consult an eye care professional who can use calibrated stereo tests.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.brown[800],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// lib/features/stereopsis_test/screens/stereopsis_result_screen.dart

class StereopsisResultScreen extends StatelessWidget {
  final int score;
  final int totalRounds;
  final StereopsisGrade grade;

  const StereopsisResultScreen({
    Key? key,
    required this.score,
    required this.totalRounds,
    required this.grade,
  }) : super(key: key);

  bool get stereopsisPresent => grade != StereopsisGrade.none && grade != StereopsisGrade.poor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Results'),
        backgroundColor: const Color(0xFF667EEA),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _buildResultHeader(),
                  const SizedBox(height: 20),
                  _buildAdviceSection(),
                  if (!stereopsisPresent) ...[
                    const SizedBox(height: 20),
                    _buildReasonsSection(),
                    const SizedBox(height: 20),
                    _buildSolutionsSection(),
                    const SizedBox(height: 20),
                    _buildAgeCriteriaSection(),
                  ],
                  const SizedBox(height: 30),
                  _buildRestartButton(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultHeader() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: stereopsisPresent
              ? [const Color(0xFFD4EDDA), const Color(0xFFC3E6CB)]
              : [const Color(0xFFF8D7DA), const Color(0xFFF5C6CB)],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: stereopsisPresent
              ? const Color(0xFF28A745)
              : const Color(0xFFDC3545),
          width: 3,
        ),
      ),
      child: Column(
        children: [
          Text(
            stereopsisPresent
                ? '✓ Stereopsis Present'
                : '✗ Stereopsis Absent',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: stereopsisPresent
                  ? const Color(0xFF155724)
                  : const Color(0xFF721C24),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            'Score: $score / $totalRounds (${grade.name.toUpperCase()})',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: stereopsisPresent
                  ? const Color(0xFF155724)
                  : const Color(0xFF721C24),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            stereopsisPresent
                ? 'Good news! You correctly identified the 3D circles. Your depth perception appears to be functioning well.'
                : 'You were unable to consistently identify the 3D circles. This may indicate reduced or absent stereopsis (depth perception).',
            style: TextStyle(
              fontSize: 18,
              color: stereopsisPresent
                  ? const Color(0xFF155724)
                  : const Color(0xFF721C24),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAdviceSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3CD),
        borderRadius: BorderRadius.circular(5),
        border: const Border(
          left: BorderSide(color: Color(0xFFFFC107), width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (!stereopsisPresent)
                const Text(
                  '⚠️ ',
                  style: TextStyle(fontSize: 20),
                ),
              Text(
                stereopsisPresent
                    ? 'Recommendation'
                    : 'Important Recommendation',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF856404),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            stereopsisPresent
                ? 'Your stereopsis (3D vision) is working! Continue regular eye check-ups to maintain healthy vision. If you experience any changes in your vision or depth perception, consult an optometrist.'
                : 'Please consult an optometrist or ophthalmologist for a comprehensive eye examination. Absent stereopsis can be due to various treatable conditions, and early intervention is crucial, especially in children.',
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF856404),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonsSection() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[300]!, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 10),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFF667EEA), width: 2),
              ),
            ),
            child: const Text(
              'Common Reasons for Absent Stereopsis',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF667EEA),
              ),
            ),
          ),
          const SizedBox(height: 15),
          _buildReasonItem(
              'Strabismus (eye misalignment) – current or past'),
          _buildReasonItem('Amblyopia (lazy eye)'),
          _buildReasonItem(
              'Large anisometropia (big power difference between eyes)'),
          _buildReasonItem('Long-standing uncorrected refractive error'),
          _buildReasonItem('Suppression (brain ignores one eye)'),
          _buildReasonItem('Late correction in childhood'),
        ],
      ),
    );
  }

  Widget _buildReasonItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '•  ',
            style: TextStyle(
              fontSize: 20,
              color: Color(0xFF667EEA),
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                children: _parseReasonText(text),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<TextSpan> _parseReasonText(String text) {
    final parts = text.split('(');
    if (parts.length > 1) {
      return [
        TextSpan(
          text: parts[0],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        TextSpan(text: '(${parts[1]}'),
      ];
    }
    return [TextSpan(text: text, style: const TextStyle(fontWeight: FontWeight.bold))];
  }

  Widget _buildSolutionsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE7F3FF),
        borderRadius: BorderRadius.circular(5),
        border: const Border(
          left: BorderSide(color: Color(0xFF0066CC), width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Treatment Solutions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0066CC),
            ),
          ),
          const SizedBox(height: 15),
          _buildSolutionItem(
              '1', 'Full & accurate refractive correction (glasses/contact lenses)'),
          _buildSolutionItem(
              '2', 'Treat amblyopia (if present) with patching or atropine therapy'),
          _buildSolutionItem('3',
              'Vision therapy / orthoptics (core solution for developing stereopsis)'),
          _buildSolutionItem('4', 'Prisms (when needed for alignment)'),
          _buildSolutionItem(
              '5', 'Referral for strabismus surgery (if indicated)'),
          _buildSolutionItem('6',
              'Functional adaptation training (when stereo can\'t be restored)'),
        ],
      ),
    );
  }

  Widget _buildSolutionItem(String number, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$number.  ',
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF004085),
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 16, color: Color(0xFF004085), height: 1.6),
                children: _parseSolutionText(text),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<TextSpan> _parseSolutionText(String text) {
    final parts = text.split('(');
    if (parts.length > 1) {
      return [
        TextSpan(
          text: parts[0],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        TextSpan(text: '(${parts[1]}'),
      ];
    }
    return [TextSpan(text: text, style: const TextStyle(fontWeight: FontWeight.bold))];
  }

  Widget _buildAgeCriteriaSection() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[300]!, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 10),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFF667EEA), width: 2),
              ),
            ),
            child: const Text(
              'Age-Based Prognosis',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF667EEA),
              ),
            ),
          ),
          const SizedBox(height: 15),
          _buildAgeCard(
            'Children <8 years',
            '⭐⭐⭐',
            'High chance',
            'of developing stereopsis with proper treatment',
          ),
          const SizedBox(height: 15),
          _buildAgeCard(
            'Teenagers',
            '⭐⭐',
            'Moderate',
            'success possible with intensive therapy',
          ),
          const SizedBox(height: 15),
          _buildAgeCard(
            'Adults',
            '⭐',
            'Limited',
            'but functional gains still possible',
          ),
        ],
      ),
    );
  }

  Widget _buildAgeCard(
      String age, String stars, String chance, String description) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Text(
            age,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            stars,
            style: const TextStyle(fontSize: 24, color: Color(0xFFFFC107)),
          ),
          const SizedBox(height: 10),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              children: [
                TextSpan(
                  text: chance,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: ' $description'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestartButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        Navigator.pop(context);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF667EEA),
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
      ),
      child: const Text(
        'Take Test Again',
        style: TextStyle(fontSize: 16, color: Colors.white),
      ),
    );
  }
}