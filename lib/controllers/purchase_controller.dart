import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/purchase_model.dart';

class PurchaseController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _purchasesRef =
      FirebaseFirestore.instance.collection('purchases');

  Future<String> addPurchase(String userId, String courseId) async {
    final docRef = await _purchasesRef.add({
      'userId': userId,
      'courseId': courseId,
      'status': 'paid',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  Future<bool> userOwnsCourse(String userId, String courseId) async {
    final snapshot = await _purchasesRef
        .where('userId', isEqualTo: userId)
        .where('courseId', isEqualTo: courseId)
        .where('status', isEqualTo: 'paid')
        .limit(1)
        .get();

    return snapshot.docs.isNotEmpty;
  }
}
