import 'package:flutter/material.dart';
import '../models/stereopsis_model.dart';

class StereopsisProvider extends ChangeNotifier {
  int _currentRound = 0;
  int _score = 0;
  final int _totalRounds = 5;
  bool _isTestComplete = false;
  
  // Example target positions (in a real app, these would be generated/randomized)
  final List<int> _correctPositions = [0, 2, 1, 3, 0]; 

  int get currentRound => _currentRound;
  int get score => _score;
  int get totalRounds => _totalRounds;
  bool get isTestComplete => _isTestComplete;
  double get progress => (_currentRound / _totalRounds).clamp(0.0, 1.0);

  void submitAnswer(int position, int correctPosition) {
    if (_isTestComplete) return;

    if (position == correctPosition) {
      _score++;
    }

    if (_currentRound < _totalRounds - 1) {
      _currentRound++;
    } else {
      _isTestComplete = true;
    }
    
    notifyListeners();
  }

  StereopsisGrade getResultGrade() {
    double percentage = _score / _totalRounds;
    if (percentage >= 1.0) return StereopsisGrade.excellent;
    if (percentage >= 0.8) return StereopsisGrade.good;
    if (percentage >= 0.6) return StereopsisGrade.fair;
    if (percentage >= 0.4) return StereopsisGrade.poor;
    return StereopsisGrade.none;
  }

  void reset() {
    _currentRound = 0;
    _score = 0;
    _isTestComplete = false;
    notifyListeners();
  }
}
