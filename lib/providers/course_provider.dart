// providers/course_provider.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';

class CourseProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Course> _courses = [];
  bool _isLoading = false;

  List<Course> get courses => _courses;
  bool get isLoading => _isLoading;

  CourseProvider() {
    listenToCourses();
  }

  void listenToCourses() {
    _firestore.collection('courses').snapshots().listen((snapshot) {
      _courses = snapshot.docs
          .map((doc) => Course.fromFirestore(doc))
          .toList();
      notifyListeners();
    });
  }

  Future<void> addCourse({
    required String title,
    required double price,
    required String description,
    bool isPublished = false,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('courses').add({
        'title': title,
        'price': price,
        'description': description,
        'isPublished': isPublished,
      });

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateCourse(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('courses').doc(id).update(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteCourse(String id) async {
    try {
      await _firestore.collection('courses').doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }

  Future<Course?> getCourse(String id) async {
    try {
      final doc = await _firestore.collection('courses').doc(id).get();
      if (doc.exists) {
        return Course.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }
}

