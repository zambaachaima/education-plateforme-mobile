import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/lesson_model.dart';

class LessonProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Lesson> _lessons = [];
  bool _isLoading = false;

  List<Lesson> get lessons => _lessons;
  bool get isLoading => _isLoading;

  void listenToLessons(String courseId) {
    _firestore
        .collection('lessons')
        .where('courseId', isEqualTo: courseId)
        .snapshots()
        .listen((snapshot) {
      _lessons = snapshot.docs
          .map((doc) => Lesson.fromFirestore(doc))
          .toList();
      notifyListeners();
    });
  }

  Future<void> addLesson({
    required String courseId,
    required String title,
    required String type,
    bool preview = false,
    String? fileUrl,
    String? fileName,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('lessons').add({
        'courseId': courseId,
        'title': title,
        'type': type,
        'preview': preview,
        'fileUrl': fileUrl,
        'fileName': fileName,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': null,
      });

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateLesson(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore.collection('lessons').doc(id).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteLesson(String id) async {
    try {
      await _firestore.collection('lessons').doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }
}