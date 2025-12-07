import 'package:cloud_firestore/cloud_firestore.dart';

class Payment {
  final String? id;
  final String userId;
  final String courseId;
  final double amount;
  final String? transactionId;
  final String status;
  final String? paymentUrl;
  final DateTime? createdAt;

  Payment({
    this.id,
    required this.userId,
    required this.courseId,
    required this.amount,
    this.transactionId,
    this.status = 'pending',
    this.paymentUrl,
    this.createdAt,
  });

  factory Payment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Payment(
      id: doc.id,
      userId: data['userId'] ?? '',
      courseId: data['courseId'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      transactionId: data['transactionId'],
      status: data['status'] ?? 'pending',
      paymentUrl: data['paymentUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'courseId': courseId,
      'amount': amount,
      'transactionId': transactionId,
      'status': status,
      'paymentUrl': paymentUrl,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}
