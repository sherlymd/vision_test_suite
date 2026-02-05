import 'package:uuid/uuid.dart';

enum EyeStatus {
  normal('Normal', 'Healthy blink rate and eye hydration levels.'),
  dryness('Potential Dryness', 'Low blink rate and excessive staring detected.'),
  suspicious('Monitoring Advised', 'Irregular blink patterns. Screen breaks recommended.');

  final String label;
  final String description;
  const EyeStatus(this.label, this.description);
}

class EyeTrackerResult {
  final String id;
  final int blinkCount;
  final double averageBlinksPerMinute;
  final Duration totalStareTime;
  final Duration totalScreenTime;
  final double screenBrightness;
  final EyeStatus status;
  final DateTime date;
  final List<String> recommendations;

  EyeTrackerResult({
    String? id,
    required this.blinkCount,
    required this.averageBlinksPerMinute,
    required this.totalStareTime,
    required this.totalScreenTime,
    required this.screenBrightness,
    required this.status,
    required this.recommendations,
    DateTime? date,
  }) : id = id ?? const Uuid().v4(),
       date = date ?? DateTime.now();

  factory EyeTrackerResult.analyze({
    required int blinkCount,
    required Duration testDuration,
    required Duration totalStareTime,
    required double screenBrightness,
  }) {
    double blinksPerMin = blinkCount / (testDuration.inSeconds / 60);
    
    EyeStatus status;
    List<String> recommendations = [];

    if (blinksPerMin >= 12) {
      status = EyeStatus.normal;
      recommendations = [
        "Keep up your healthy habits.",
        "Maintain current lighting and distance."
      ];
    } else if (blinksPerMin >= 6) {
      status = EyeStatus.suspicious;
      recommendations = [
        "Remember the 20-20-20 rule: Every 20 minutes, look at something 20 feet away for 20 seconds.",
        "Slightly reduce screen brightness to lower eye strain.",
        "Consciously try to blink more frequently while reading."
      ];
    } else {
      status = EyeStatus.dryness;
      recommendations = [
        "High risk of Digital Eye Strain detected.",
        "Use artificial tears or lubricating eye drops as advised by a doctor.",
        "Significantly reduce continuous screen time.",
        "Ensure your screen is at least 15-20 degrees below eye level.",
        "Consult an ophthalmologist for a clinical dry eye assessment."
      ];
    }

    return EyeTrackerResult(
      blinkCount: blinkCount,
      averageBlinksPerMinute: blinksPerMin,
      totalStareTime: totalStareTime,
      totalScreenTime: testDuration,
      screenBrightness: screenBrightness,
      status: status,
      recommendations: recommendations,
    );
  }
}
