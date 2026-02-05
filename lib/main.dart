import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/providers/stereopsis_provider.dart';
import 'data/providers/eye_tracker_provider.dart';
import 'data/providers/cover_test_provider.dart';
import 'data/providers/visual_field_provider.dart';
import 'features/home/screens/home_screen.dart';
import 'features/stereopsis_test/screens/stereopsis_test_screen.dart';
import 'features/cover_test/screens/cover_test_screen.dart';
import 'features/visual_field/screens/visual_field_screen.dart';
import 'features/history/screens/test_history_screen.dart';
import 'features/eye_tracker/screens/eye_tracker_screen.dart';
import 'features/torchlight_test/screens/torchlight_home_screen.dart';
import 'features/extraocular_muscle_test/screens/extraocular_muscle_test_screen.dart';

void main() {
  runApp(const VisionTestSuite());
}

class VisionTestSuite extends StatelessWidget {
  const VisionTestSuite({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StereopsisProvider()),
        ChangeNotifierProvider(create: (_) => EyeTrackerProvider()),
        ChangeNotifierProvider(create: (_) => CoverTestProvider()),
        ChangeNotifierProvider(create: (_) => VisualFieldProvider()),
      ],
      child: MaterialApp(
        title: 'Vision Test Suite',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/stereopsis': (context) => const StereopsisTestScreen(),
          '/cover-test': (context) => const CoverTestScreen(),
          '/visual-field': (context) => const VisualFieldScreen(),
          '/history': (context) => const TestHistoryScreen(),
          '/eye-tracker': (context) => const EyeTrackerScreen(),
          '/torchlight': (context) => const TorchlightHomeScreen(),
          '/extraocular-test': (context) => const ExtraocularMuscleTestScreen(),
        },
      ),
    );
  }
}
