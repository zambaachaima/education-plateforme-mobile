import 'package:cloud_firestore/cloud_firestore.dart';

class PurchaseProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addPurchase(String userId, String courseId) async {
    await _firestore.collection('purchases').add({
      'userId': userId,
      'courseId': courseId,
      'status': 'paid',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> userOwnsCourse(String userId, String courseId) async {
    final query = await _firestore
        .collection('purchases')
        .where('userId', isEqualTo: userId)
        .where('courseId', isEqualTo: courseId)
        .where('status', isEqualTo: 'paid')
        .get();

    return query.docs.isNotEmpty;
  }

  Stream<List<String>> getUserOwnedCourses(String userId) {
    return _firestore
        .collection('purchases')
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'paid')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => doc.data()['courseId'] as String)
            .toList());
  }
}
