import 'package:cloud_firestore/cloud_firestore.dart';

class Answer {
  final String questionId;
  final int? selectedIndex;

  Answer({
    required this.questionId,
    this.selectedIndex,
  });

  factory Answer.fromMap(Map<String, dynamic> map) {
    return Answer(
      questionId: map['questionId'] ?? '',
      selectedIndex: map['selectedIndex'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'questionId': questionId,
      'selectedIndex': selectedIndex,
    };
  }
}
