import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quiz_attempt_model.dart';

class QuizAttemptController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _attemptsRef =
      FirebaseFirestore.instance.collection('quizAttempts');

  Future<String> addAttempt(QuizAttempt attempt) async {
    final docRef = await _attemptsRef.add(attempt.toMap());
    return docRef.id;
  }

  Future<List<QuizAttempt>> fetchAttemptsForQuizByUser(
      String quizId, String userId) async {
    final snapshot = await _attemptsRef
        .where('quizId', isEqualTo: quizId)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => QuizAttempt.fromFirestore(doc))
        .toList();
  }

  Future<List<QuizAttempt>> fetchAllAttemptsForUser(String userId) async {
    final snapshot = await _attemptsRef
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => QuizAttempt.fromFirestore(doc))
        .toList();
  }
}
