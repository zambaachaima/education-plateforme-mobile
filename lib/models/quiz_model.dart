import 'package:cloud_firestore/cloud_firestore.dart';
import 'question_model.dart';

class Quiz {
  final String? id;
  final String courseId;
  final String title;
  final String description;
  final List<Question> questions;
  final int passScore;
  final int? maxAttempts;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Quiz({
    this.id,
    required this.courseId,
    this.title = '',
    this.description = '',
    this.questions = const [],
    this.passScore = 70,
    this.maxAttempts,
    this.createdAt,
    this.updatedAt,
  });

  factory Quiz.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Quiz(
      id: doc.id,
      courseId: data['courseId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      questions: (data['questions'] as List<dynamic>?)
              ?.map((q) => Question.fromMap(q))
              .toList() ??
          [],
      passScore: data['passScore'] ?? 70,
      maxAttempts: data['maxAttempts'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'title': title,
      'description': description,
      'questions': questions.map((q) => q.toMap()).toList(),
      'passScore': passScore,
      'maxAttempts': maxAttempts,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'updatedAt': updatedAt,
    };
  }
}
