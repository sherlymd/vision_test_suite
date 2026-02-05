import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/visual_field_model.dart';

class VisualFieldProvider extends ChangeNotifier {
  bool _isTestActive = false;
  int _currentStimulusIndex = 0;
  final List<Stimulus> _stimuli = [];
  final List<Stimulus> _results = [];
  Stimulus? _activeStimulus;
  
  bool get isTestActive => _isTestActive;
  Stimulus? get activeStimulus => _activeStimulus;
  double get progress => _stimuli.isEmpty ? 0 : (_currentStimulusIndex / _stimuli.length);
  bool get isComplete => _currentStimulusIndex >= _stimuli.length && _stimuli.isNotEmpty;

  void startTest() {
    _stimuli.clear();
    _results.clear();
    _currentStimulusIndex = 0;
    _isTestActive = true;
    
    // Generate structured stimuli across quadrants
    final random = math.Random();
    
    // Coordinates range from 0.15 to 0.85 to be "closer to middle"
    // and away from the extreme screen edges.
    for (int i = 0; i < 20; i++) {
       // Spread stimuli across quadrants (0: TR, 1: TL, 2: BR, 3: BL)
       final quadrantIndex = i % 4;
       final quadrant = VisualFieldQuadrant.values[quadrantIndex];
       
       double dx, dy;
       // Define bounds for each quadrant within the 0.05-0.95 extreme zone
       switch (quadrantIndex) {
         case 0: // topRight (x: 0.5-0.95, y: 0.05-0.5)
           dx = 0.5 + random.nextDouble() * 0.45;
           dy = 0.05 + random.nextDouble() * 0.45;
           break;
         case 1: // topLeft (x: 0.05-0.5, y: 0.05-0.5)
           dx = 0.05 + random.nextDouble() * 0.45;
           dy = 0.05 + random.nextDouble() * 0.45;
           break;
         case 2: // bottomRight (x: 0.5-0.95, y: 0.5-0.95)
           dx = 0.5 + random.nextDouble() * 0.45;
           dy = 0.5 + random.nextDouble() * 0.45;
           break;
         case 3: // bottomLeft (x: 0.05-0.5, y: 0.5-0.95)
           dx = 0.05 + random.nextDouble() * 0.45;
           dy = 0.5 + random.nextDouble() * 0.45;
           break;
         default:
           dx = 0.5; dy = 0.5;
       }

       _stimuli.add(Stimulus(
         position: Offset(dx, dy),
         quadrant: quadrant,
         intensity: 0.1 + random.nextDouble() * 0.9, // 0.1 to 1.0 intensity
       ));
    }
    
    // Shuffle stimuli so they don't appear in quadrant order
    _stimuli.shuffle();
    
    _showNextStimulus();
  }

  void _showNextStimulus() {
    if (_currentStimulusIndex < _stimuli.length) {
      _activeStimulus = null;
      notifyListeners();

      // Random delay before showing the next dot
      Future.delayed(Duration(milliseconds: 1000 + math.Random().nextInt(2000)), () {
        if (!_isTestActive) return;
        
        _activeStimulus = _stimuli[_currentStimulusIndex];
        final int capturedIndex = _currentStimulusIndex;
        notifyListeners();
        
        // Allow up to 1.5 seconds for detection
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (_isTestActive && _activeStimulus != null && _currentStimulusIndex == capturedIndex) {
            _recordResponse(false);
          }
        });
      });
    } else {
      _isTestActive = false;
      notifyListeners();
    }
  }

  void recordDetection() {
    if (_isTestActive && _activeStimulus != null) {
      _recordResponse(true);
    }
  }

  void _recordResponse(bool detected) {
    if (_activeStimulus == null) return;
    
    final result = _activeStimulus!;
    result.isDetected = detected;
    _results.add(result);
    
    _activeStimulus = null;
    _currentStimulusIndex++;
    notifyListeners();
    
    _showNextStimulus();
  }

  Map<VisualFieldQuadrant, double> getQuadrantResults() {
    Map<VisualFieldQuadrant, int> totalPerQuadrant = {};
    Map<VisualFieldQuadrant, int> detectedPerQuadrant = {};
    
    for (var r in _results) {
      totalPerQuadrant[r.quadrant] = (totalPerQuadrant[r.quadrant] ?? 0) + 1;
      if (r.isDetected) {
        detectedPerQuadrant[r.quadrant] = (detectedPerQuadrant[r.quadrant] ?? 0) + 1;
      }
    }
    
    Map<VisualFieldQuadrant, double> sensitivity = {};
    for (var q in VisualFieldQuadrant.values) {
      int total = totalPerQuadrant[q] ?? 0;
      int detected = detectedPerQuadrant[q] ?? 0;
      sensitivity[q] = total == 0 ? 0 : (detected / total);
    }
    
    return sensitivity;
  }
  
  int get detectedCount => _results.where((r) => r.isDetected).length;
  int get totalCount => _results.length;

  String getInterpretation() {
    final sensitivity = getQuadrantResults();
    List<String> findings = [];
    
    sensitivity.forEach((quadrant, score) {
      if (score < 0.7) {
        String level = score < 0.4 ? "Significant" : "Mild";
        findings.add("$level sensitivity reduction in the ${quadrant.label}");
      }
    });
    
    if (findings.isEmpty) {
      return "No significant peripheral vision defects detected. All quadrants show normal sensitivity.";
    } else {
      return "Potential visual field defects identified:\n• ${findings.join("\n• ")}";
    }
  }

  List<Stimulus> get results => List.unmodifiable(_results);
  
  void reset() {
    _isTestActive = false;
    _activeStimulus = null;
    _currentStimulusIndex = 0;
    _stimuli.clear();
    _results.clear();
    notifyListeners();
  }
}
