
enum StereopsisGrade {
  excellent('Excellent', 'Superior depth perception (40 seconds of arc)'),
  good('Good', 'Normal depth perception (100 seconds of arc)'),
  fair('Fair', 'Subnormal depth perception (200-400 seconds of arc)'),
  poor('Poor', 'Limited depth perception'),
  none('None', 'No stereopsis detected');

  final String label;
  final String description;
  const StereopsisGrade(this.label, this.description);
}

class StereopsisTestResult {
  final String id;
  final StereopsisGrade grade;
  final int score;
  final int totalRounds;
  final DateTime date;

  StereopsisTestResult({
    required this.id,
    required this.grade,
    required this.score,
    required this.totalRounds,
    DateTime? date,
  }) : date = date ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'grade': grade.name,
      'score': score,
      'totalRounds': totalRounds,
      'date': date.toIso8601String(),
    };
  }

  factory StereopsisTestResult.fromJson(Map<String, dynamic> json) {
    return StereopsisTestResult(
      id: json['id'],
      grade: StereopsisGrade.values.firstWhere((e) => e.name == json['grade']),
      score: json['score'],
      totalRounds: json['totalRounds'],
      date: DateTime.parse(json['date']),
    );
  }
}

class StereopsisTarget {
  final int id;
  final String imagePath;
  final int correctPosition; // 0: Top, 1: Bottom, 2: Left, 3: Right

  StereopsisTarget({
    required this.id,
    required this.imagePath,
    required this.correctPosition,
  });
}
