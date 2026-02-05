import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;
import 'package:vision_test_suite/data/models/eye_tracker_model.dart';

/// Event data for a detected blink
class BlinkEvent {
  final DateTime timestamp;
  final double leftEAR;
  final double rightEAR;
  final double confidence;
  final int duration; // milliseconds

  BlinkEvent({
    required this.timestamp,
    required this.leftEAR,
    required this.rightEAR,
    required this.confidence,
    required this.duration,
  });
}

class EyeTrackerProvider extends ChangeNotifier {
  // EAR & Probability Thresholds (Optimized for Reading/Looking Down)
  static const double EAR_THRESHOLD = 0.18;  // Below this = closed
  static const double EAR_RECOVER = 0.22;    // Above this = open
  static const double PROB_THRESHOLD = 0.25; // Below this = closed (ML Kit)
  static const double PROB_RECOVER = 0.45;   // Above this = open (ML Kit)
  static const int CONSEC_FRAMES = 1;        // Min frames to confirm blink
  
  static const int MIN_BLINK_DURATION_MS = 60;
  static const int MAX_BLINK_DURATION_MS = 500;
  static const int MIN_BETWEEN_BLINKS_MS = 250;

  // State
  bool _isTestRunning = false;
  int _blinkCount = 0;
  DateTime? _testStartTime;
  Duration _totalStareTime = Duration.zero;
  double _screenBrightness = 0.5;
  EyeTrackerResult? _finalResult;

  // ML & Camera
  CameraController? _cameraController;
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true, 
      enableTracking: true,
      enableContours: true, // Enable for EAR calculation
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  // EAR Detection State
  bool _isProcessing = false;
  int _sensorOrientation = 0;
  List<BlinkEvent> _blinkHistory = [];
  int _consecutiveFrames = 0;
  DateTime? _blinkStartTime;
  bool _inBlinkState = false;
  DateTime? _lastBlinkTime = null;
  
  // Real-time BPM calculation (last 60 seconds rolling window)
  double _currentBPM = 0.0;
  
  double _currentLeftEAR = 0.0;
  double _currentRightEAR = 0.0;
  double _currentLeftProb = 1.0;
  double _currentRightProb = 1.0;
  bool _faceDetected = false;
  bool _debugMode = false;

  // Getters
  bool get isTestRunning => _isTestRunning;
  int get blinkCount => _blinkCount;
  Duration get currentDuration => _testStartTime != null 
      ? DateTime.now().difference(_testStartTime!) 
      : Duration.zero;
  EyeTrackerResult? get finalResult => _finalResult;
  double get currentLeftEAR => _currentLeftEAR;
  double get currentRightEAR => _currentRightEAR;
  double get currentLeftProb => _currentLeftProb;
  double get currentRightProb => _currentRightProb;
  bool get faceDetected => _faceDetected;
  double get currentBPM => _currentBPM;
  bool get debugMode => _debugMode;
  int get sensorOrientation => _sensorOrientation;
  int get timeSinceLastBlink => _lastBlinkTime != null
      ? DateTime.now().difference(_lastBlinkTime!).inMilliseconds
      : 999999;
  double get blinkRate => _blinkHistory.isEmpty ? 0.0 : _blinkHistory.length / (currentDuration.inMinutes.clamp(1, 999));

  final List<String> readingContent = [
    "Digital Eye Strain and the Importance of Blinking",
    "On average, humans blink about 15-20 times per minute. However, researchers have found that when we focus on digital screens—like smartphones, tablets, or computers—our blink rate can drop by as much as 60% to 70%.",
    "This reduced blinking is a primary cause of 'Digital Eye Strain' or 'Computer Vision Syndrome.' When we don't blink enough, the tear film that protects and hydrates our eyes evaporates more quickly than it can be replenished. This leads to symptoms like dryness, itching, redness, and even blurred vision.",
    "The 20-20-20 rule is a simple but effective strategy: Every 20 minutes, look at something 20 feet away for at least 20 seconds. This allows your eye muscles to relax and encourages normal blinking patterns.",
    "Proper ergonomics also play a role. Your screen should be about 20-28 inches from your eyes and slightly below eye level. This position reduces the exposed surface area of your eye, slowing down tear evaporation.",
    "Take a moment now to consciously blink. Feel the refreshment? Regular breaks and mindful blinking can save your vision from long-term fatigue."
  ];

  void toggleDebugMode() {
    _debugMode = !_debugMode;
    notifyListeners();
  }

  Future<void> startTest(CameraController controller) async {
    _cameraController = controller;
    _sensorOrientation = controller.description.sensorOrientation;
    _isTestRunning = true;
    _blinkCount = 0;
    _totalStareTime = Duration.zero;
    _testStartTime = DateTime.now();
    _finalResult = null;
    _blinkHistory.clear();
    _inBlinkState = false;
    _blinkStartTime = null;
    _lastBlinkTime = null;
    _consecutiveFrames = 0;
    _currentBPM = 0.0;

    try {
      _screenBrightness = await ScreenBrightness().application;
    } catch (_) {
      _screenBrightness = 0.5;
    }

    _startImageStream();
    notifyListeners();
  }

  void _startImageStream() {
    _cameraController?.startImageStream((CameraImage image) async {
      if (_isProcessing) return;
      _isProcessing = true;

      try {
        final faces = await _processImage(image);
        if (faces.isNotEmpty) {
          _analyzeFaceEAR(faces.first);
        }
      } catch (e) {
        debugPrint('Error processing image: $e');
      } finally {
        _isProcessing = false;
      }
    });
  }

  Future<List<Face>> _processImage(CameraImage image) async {
    final bytes = _convertYUV420ToNV21(image);

    final inputImage = InputImage.fromBytes(
      bytes: bytes, 
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: _getImageRotation(),
        format: InputImageFormat.nv21,
        bytesPerRow: image.width, // We've removed padding in our converter
      ),
    );
    return await _faceDetector.processImage(inputImage);
  }

  Uint8List _convertYUV420ToNV21(CameraImage image) {
    final width = image.width;
    final height = image.height;
    
    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    final yBuffer = yPlane.bytes;
    final uBuffer = uPlane.bytes;
    final vBuffer = vPlane.bytes;

    final numPixels = width * height;
    final nv21 = Uint8List(numPixels + (numPixels ~/ 2));

    // Copy Y plane (Luminance) - Handles padding
    int idY = 0;
    for (int row = 0; row < height; row++) {
      int rowOffset = row * yPlane.bytesPerRow;
      for (int col = 0; col < width; col++) {
        nv21[idY++] = yBuffer[rowOffset + col];
      }
    }

    // Interleave V and U (Chrominance) - Handles padding and subsampling
    // NV21 format is YYYY...VUVU
    int idUV = numPixels;
    final int uvWidth = width ~/ 2;
    final int uvHeight = height ~/ 2;
    final int uPixelStride = uPlane.bytesPerPixel ?? 1;
    final int vPixelStride = vPlane.bytesPerPixel ?? 1;
    final int uRowStride = uPlane.bytesPerRow;
    final int vRowStride = vPlane.bytesPerRow;
    
    for (int row = 0; row < uvHeight; row++) {
      int uRowOffset = row * uRowStride;
      int vRowOffset = row * vRowStride;
      for (int col = 0; col < uvWidth; col++) {
        int uColOffset = col * uPixelStride;
        int vColOffset = col * vPixelStride;
        
        if (idUV < nv21.length - 1) {
          // NV21 specific: V then U
          nv21[idUV++] = vBuffer[vRowOffset + vColOffset];
          nv21[idUV++] = uBuffer[uRowOffset + uColOffset];
        }
      }
    }

    return nv21;
  }

  InputImageRotation _getImageRotation() {
    // For front camera, orientation is usually 270. 
    // We map it to the corresponding InputImageRotation.
    switch (_sensorOrientation) {
      case 0:
        return InputImageRotation.rotation0deg;
      case 90:
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      default:
        return InputImageRotation.rotation0deg;
    }
  }

  /// Calculates Eye Aspect Ratio (EAR) using OpenCV norm principles
  double _calculateEAR(FaceContour? contour) {
    if (contour == null || contour.points.length < 16) return 1.0;
    
    final points = contour.points;
    
    // Indices for EAR (based on ML Kit's 16-point eye contour)
    // Horizontal distance: points[0] to points[8]
    // Vertical 1: points[4] to points[12]
    // Vertical 2: points[5] to points[11]
    
    double dist(Point p1, Point p2) {
      // Use OpenCV-style norm calculation
      return sqrt(pow(p1.x - p2.x, 2) + pow(p1.y - p2.y, 2));
    }

    double v1 = dist(points[4], points[12]);
    double v2 = dist(points[5], points[11]);
    double h = dist(points[0], points[8]);

    if (h == 0) return 1.0;
    return (v1 + v2) / (2.0 * h);
  }

  void _analyzeFaceEAR(Face face) {
    _faceDetected = true;
    final leftContour = face.contours[FaceContourType.leftEye];
    final rightContour = face.contours[FaceContourType.rightEye];

    _currentLeftEAR = _calculateEAR(leftContour);
    _currentRightEAR = _calculateEAR(rightContour);
    
    // Also use ML Kit's classification probability if available
    _currentLeftProb = face.leftEyeOpenProbability ?? 1.0;
    _currentRightProb = face.rightEyeOpenProbability ?? 1.0;

    // Use a hybrid approach: if either method detects a blink
    // Probability is usually more robust to head pose than manual EAR
    double avgEAR = (_currentLeftEAR + _currentRightEAR) / 2.0;
    double avgProb = (_currentLeftProb + _currentRightProb) / 2.0;

    DateTime now = DateTime.now();

    // Trigger blink if probability is low OR EAR is very low
    bool isClosed = (avgProb < PROB_THRESHOLD) || (avgEAR < EAR_THRESHOLD);
    // Easy recovery: if EITHER method says it's open, it's probably open (better for reading)
    bool isOpened = (avgProb > PROB_RECOVER) || (avgEAR > EAR_RECOVER);

    if (isClosed) {
      _consecutiveFrames++;
      if (!_inBlinkState && _consecutiveFrames >= CONSEC_FRAMES) {
        _inBlinkState = true;
        _blinkStartTime = now;
      }
    } else if (isOpened) {
      if (_inBlinkState && _blinkStartTime != null) {
        int duration = now.difference(_blinkStartTime!).inMilliseconds;
        
        if (duration >= MIN_BLINK_DURATION_MS && duration <= MAX_BLINK_DURATION_MS) {
          bool isDuplicate = false;
          if (_lastBlinkTime != null) {
            if (now.difference(_lastBlinkTime!).inMilliseconds < MIN_BETWEEN_BLINKS_MS) {
              isDuplicate = true;
            }
          }

          if (!isDuplicate) {
            _blinkCount++;
            _lastBlinkTime = now;
            _blinkHistory.add(BlinkEvent(
              timestamp: now,
              leftEAR: _currentLeftEAR,
              rightEAR: _currentRightEAR,
              confidence: 1.0 - (avgProb < avgEAR ? avgProb : avgEAR),
              duration: duration,
            ));
            _updateBPM();
          }
        }
        _inBlinkState = false;
        _blinkStartTime = null;
      }
      _consecutiveFrames = 0;
    }

    notifyListeners();
  }

  void _updateBPM() {
    final now = DateTime.now();
    final oneMinuteAgo = now.subtract(const Duration(seconds: 60));
    
    // Clean up history older than 60 seconds
    _blinkHistory.removeWhere((e) => e.timestamp.isBefore(oneMinuteAgo));
    
    // Calculate BPM based on blinks in the last minute
    _currentBPM = _blinkHistory.length.toDouble();
  }

  Future<void> stopTest() async {
    if (!_isTestRunning) return;

    _isTestRunning = false;
    await _cameraController?.stopImageStream();

    final testDuration = DateTime.now().difference(_testStartTime!);
    
    _finalResult = EyeTrackerResult.analyze(
      blinkCount: _blinkCount,
      testDuration: testDuration,
      totalStareTime: _totalStareTime,
      screenBrightness: _screenBrightness,
    );

    notifyListeners();
  }

  @override
  void dispose() {
    _faceDetector.close();
    super.dispose();
  }
}
