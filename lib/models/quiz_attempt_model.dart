import 'package:cloud_firestore/cloud_firestore.dart';
import 'answer_modal.dart';

class QuizAttempt {
  final String? id;
  final String quizId;
  final String userId;
  final String quizTitle;
  final List<Answer> answers;
  final int score;
  final bool passed;
  final DateTime? createdAt;

  QuizAttempt({
    this.id,
    required this.quizId,
    required this.userId,
    this.quizTitle = '',
    this.answers = const [],
    this.score = 0,
    this.passed = false,
    this.createdAt,
  });

  factory QuizAttempt.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuizAttempt(
      id: doc.id,
      quizId: data['quizId'] ?? '',
      userId: data['userId'] ?? '',
      quizTitle: data['quizTitle'] ?? '',
      answers: (data['answers'] as List<dynamic>?)
              ?.map((a) => Answer.fromMap(a))
              .toList() ??
          [],
      score: data['score'] ?? 0,
      passed: data['passed'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'quizId': quizId,
      'userId': userId,
      'quizTitle': quizTitle,
      'answers': answers.map((a) => a.toMap()).toList(),
      'score': score,
      'passed': passed,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}

