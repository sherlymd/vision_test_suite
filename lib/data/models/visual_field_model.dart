import 'package:flutter/material.dart';

enum VisualFieldQuadrant {
  topRight('Upper Temporal'),
  topLeft('Upper Nasal'),
  bottomRight('Lower Temporal'),
  bottomLeft('Lower Nasal'),
  center('Central');

  final String label;
  const VisualFieldQuadrant(this.label);
}

class Stimulus {
  final Offset position;
  final VisualFieldQuadrant quadrant;
  final double intensity; // 0.1 to 1.0 (faint to bright)
  bool isDetected;

  Stimulus({
    required this.position,
    required this.quadrant,
    this.intensity = 1.0,
    this.isDetected = false,
  });
}

class VisualFieldResult {
  final String id;
  final Map<VisualFieldQuadrant, double> quadrantSensitivity;
  final int totalStimuli;
  final int detectedStimuli;
  final DateTime date;

  VisualFieldResult({
    required this.id,
    required this.quadrantSensitivity,
    required this.totalStimuli,
    required this.detectedStimuli,
    DateTime? date,
  }) : date = date ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quadrantSensitivity': quadrantSensitivity.map((key, value) => MapEntry(key.name, value)),
      'totalStimuli': totalStimuli,
      'detectedStimuli': detectedStimuli,
      'date': date.toIso8601String(),
    };
  }

  factory VisualFieldResult.fromJson(Map<String, dynamic> json) {
    final sensitivityMap = (json['quadrantSensitivity'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(
        VisualFieldQuadrant.values.firstWhere((e) => e.name == key),
        (value as num).toDouble(),
      ),
    );
    
    return VisualFieldResult(
      id: json['id'],
      quadrantSensitivity: sensitivityMap,
      totalStimuli: json['totalStimuli'],
      detectedStimuli: json['detectedStimuli'],
      date: DateTime.parse(json['date']),
    );
  }
  
  double get overallSensitivity => totalStimuli > 0 ? (detectedStimuli / totalStimuli) : 0.0;
}
