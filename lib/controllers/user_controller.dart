import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _usersRef =
      FirebaseFirestore.instance.collection('users');

  Stream<List<UserModel>> listenUsers() {
    return _usersRef.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList());
  }

  Future<UserModel?> getUser(String id) async {
    final doc = await _usersRef.doc(id).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<String> addUser(UserModel user) async {
    final docRef = await _usersRef.add(user.toMap());
    return docRef.id;
  }

  Future<void> updateUser(String id, Map<String, dynamic> data) async {
    await _usersRef.doc(id).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteUser(String id) async {
    await _usersRef.doc(id).delete();
  }
}
