import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

enum EOMTestPhase {
  preparation,
  hPattern,
  starPattern,
  gazeHold,
  complete
}

class ExtraocularMuscleProvider extends ChangeNotifier {
  EOMTestPhase _currentPhase = EOMTestPhase.preparation;
  bool _isRecording = false;
  double _deviceTilt = 0.0;
  StreamSubscription? _accelerometerSubscription;
  
  // Getters
  EOMTestPhase get currentPhase => _currentPhase;
  bool get isRecording => _isRecording;
  double get deviceTilt => _deviceTilt;
  bool get isAligned => _deviceTilt.abs() < 10.0; // Device should be relatively upright

  ExtraocularMuscleProvider() {
    _startSensorMonitoring();
  }

  void _startSensorMonitoring() {
    _accelerometerSubscription = accelerometerEvents.listen((AccelerometerEvent event) {
      // Simple tilt calculation (y-axis for portrait orientation)
      _deviceTilt = event.y;
      notifyListeners();
    });
  }

  void startTest() {
    _currentPhase = EOMTestPhase.hPattern;
    _isRecording = true;
    notifyListeners();
  }

  void nextPhase() {
    switch (_currentPhase) {
      case EOMTestPhase.hPattern:
        _currentPhase = EOMTestPhase.starPattern;
        break;
      case EOMTestPhase.starPattern:
        _currentPhase = EOMTestPhase.gazeHold;
        break;
      case EOMTestPhase.gazeHold:
        _currentPhase = EOMTestPhase.complete;
        _isRecording = false;
        break;
      default:
        break;
    }
    notifyListeners();
  }

  void setRecording(bool value) {
    _isRecording = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _accelerometerSubscription?.cancel();
    super.dispose();
  }
}
