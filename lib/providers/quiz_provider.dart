import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quiz_model.dart';

class QuizProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Quiz> _quizzes = [];
  bool _isLoading = false;

  List<Quiz> get quizzes => _quizzes;
  bool get isLoading => _isLoading;

  void listenToQuizzes(String courseId) {
    _firestore
        .collection('quizzes')
        .where('courseId', isEqualTo: courseId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      _quizzes = snapshot.docs
          .map((doc) => Quiz.fromFirestore(doc))
          .toList();
      notifyListeners();
    });
  }

  Future<Quiz?> getQuizById(String quizId) async {
    try {
      final doc = await _firestore.collection('quizzes').doc(quizId).get();
      if (doc.exists) {
        return Quiz.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addQuiz(Quiz quiz) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('quizzes').add(quiz.toMap());

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateQuiz(String id, Quiz quiz) async {
    try {
      await _firestore.collection('quizzes').doc(id).update(quiz.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteQuiz(String id) async {
    try {
      await _firestore.collection('quizzes').doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }
}
