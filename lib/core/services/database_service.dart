import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vision_test_suite/data/models/cover_test_model.dart';
import 'package:vision_test_suite/data/models/stereopsis_model.dart';
import 'package:vision_test_suite/data/models/visual_field_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stereopsis Results
  Future<void> saveStereopsisResult(StereopsisTestResult result, String userId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('stereopsis_results')
        .doc(result.id)
        .set(result.toJson());
  }

  Stream<List<StereopsisTestResult>> getStereopsisResults(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('stereopsis_results')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => StereopsisTestResult.fromJson(doc.data()))
            .toList());
  }

  // Cover Test Results
  Future<void> saveCoverTestResult(CoverTestResult result, String userId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('cover_test_results')
        .doc(result.id)
        .set(result.toJson());
  }

  Stream<List<CoverTestResult>> getCoverTestResults(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('cover_test_results')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CoverTestResult.fromJson(doc.data()))
            .toList());
  }

  // Visual Field Results
  Future<void> saveVisualFieldResult(VisualFieldResult result, String userId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('visual_field_results')
        .doc(result.id)
        .set(result.toJson());
  }

  Stream<List<VisualFieldResult>> getVisualFieldResults(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('visual_field_results')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => VisualFieldResult.fromJson(doc.data()))
            .toList());
  }
}
