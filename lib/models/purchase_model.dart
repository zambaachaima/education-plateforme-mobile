import 'package:cloud_firestore/cloud_firestore.dart';

class Purchase {
  final String? id;
  final String userId;
  final String courseId;
  final String status;
  final DateTime? createdAt;

  Purchase({
    this.id,
    required this.userId,
    required this.courseId,
    this.status = 'pending',
    this.createdAt,
  });

  factory Purchase.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Purchase(
      id: doc.id,
      userId: data['userId'] ?? '',
      courseId: data['courseId'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'courseId': courseId,
      'status': status,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}
