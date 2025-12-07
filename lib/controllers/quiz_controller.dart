import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quiz_model.dart';

class QuizController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _quizzesRef =
      FirebaseFirestore.instance.collection('quizzes');

  Stream<List<Quiz>> listenQuizzesForCourse(String courseId) {
    return _quizzesRef
        .where('courseId', isEqualTo: courseId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Quiz.fromFirestore(doc)).toList());
  }

  Future<Quiz?> getQuizById(String quizId) async {
    final doc = await _quizzesRef.doc(quizId).get();
    if (!doc.exists) return null;
    return Quiz.fromFirestore(doc);
  }

  Future<String> addQuiz(Quiz quiz) async {
    final docRef = await _quizzesRef.add(quiz.toMap());
    return docRef.id;
  }

  Future<void> updateQuiz(String quizId, Quiz quiz) async {
    await _quizzesRef.doc(quizId).update({
      ...quiz.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteQuiz(String quizId) async {
    await _quizzesRef.doc(quizId).delete();
  }
}
