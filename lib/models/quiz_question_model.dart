import 'package:cloud_firestore/cloud_firestore.dart';

class QuizQuestion {
  final String id;
  final String text;
  final List<String> choices;
  final int correctAnswerIndex;
  final String explanation;

  QuizQuestion({
    required this.id,
    required this.text,
    required this.choices,
    required this.correctAnswerIndex,
    required this.explanation,
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    return QuizQuestion(
      id: map['id'],
      text: map['text'] ?? '',
      choices: List<String>.from(map['choices']),
      correctAnswerIndex: map['correctAnswerIndex'] ?? 0,
      explanation: map['explanation'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'choices': choices,
      'correctAnswerIndex': correctAnswerIndex,
      'explanation': explanation,
    };
  }
}
