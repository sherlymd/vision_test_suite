
enum EyeMovement {
  none('No Movement', 'The eye remained steady'),
  inward('Inward', 'Movement towards the nose (adduction)'),
  outward('Outward', 'Movement away from the nose (abduction)'),
  upward('Upward', 'Movement towards the forehead'),
  downward('Downward', 'Movement towards the cheek');

  final String label;
  final String description;
  const EyeMovement(this.label, this.description);
}

enum AlignmentStatus {
  normal('Normal', 'No significant ocular deviation detected'),
  esotropia('Esotropia', 'Inward eye deviation (in-turning)'),
  exotropia('Exotropia', 'Outward eye deviation (out-turning)'),
  hypertropia('Hypertropia', 'Upward eye deviation'),
  hypotropia('Hypotropia', 'Downward eye deviation'),
  esophoria('Esophoria', 'Latent inward deviation revealed on uncovering'),
  exophoria('Exophoria', 'Latent outward deviation revealed on uncovering'),
  inconclusive('Inconclusive', 'Movement detected but pattern unclear');

  final String label;
  final String description;
  const AlignmentStatus(this.label, this.description);
}

class CoverTestObservation {
  final String eye; // 'Right' or 'Left'
  final String phase; // 'Covering' or 'Uncovering'
  final EyeMovement movement;

  CoverTestObservation({
    required this.eye,
    required this.phase,
    required this.movement,
  });

  Map<String, dynamic> toJson() => {
    'eye': eye,
    'phase': phase,
    'movement': movement.name,
  };

  factory CoverTestObservation.fromJson(Map<String, dynamic> json) => CoverTestObservation(
    eye: json['eye'],
    phase: json['phase'],
    movement: EyeMovement.values.firstWhere((e) => e.name == json['movement']),
  );
}

class CoverTestResult {
  final String id;
  final DateTime date;
  final AlignmentStatus rightEyeStatus;
  final AlignmentStatus leftEyeStatus;
  final List<CoverTestObservation> observations;

  CoverTestResult({
    required this.id,
    required this.date,
    required this.rightEyeStatus,
    required this.leftEyeStatus,
    required this.observations,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'rightEyeStatus': rightEyeStatus.name,
      'leftEyeStatus': leftEyeStatus.name,
      'observations': observations.map((o) => o.toJson()).toList(),
    };
  }

  factory CoverTestResult.fromJson(Map<String, dynamic> json) {
    return CoverTestResult(
      id: json['id'],
      date: DateTime.parse(json['date']),
      rightEyeStatus: AlignmentStatus.values.firstWhere((e) => e.name == json['rightEyeStatus']),
      leftEyeStatus: AlignmentStatus.values.firstWhere((e) => e.name == json['leftEyeStatus']),
      observations: (json['observations'] as List)
          .map((o) => CoverTestObservation.fromJson(o))
          .toList(),
    );
  }
  
  bool get hasDeviation => 
    rightEyeStatus != AlignmentStatus.normal || 
    leftEyeStatus != AlignmentStatus.normal;
}
