import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '/models/user_model.dart';

class UserProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<UserModel> _users = [];
  bool _isLoading = false;
  StreamSubscription? _userSubscription;

  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;

  UserProvider() {
    listenToUsers();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void listenToUsers() {
    _userSubscription?.cancel();

    _userSubscription =
        _firestore.collection('users').snapshots().listen((snapshot) {
      _users = snapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
      notifyListeners();
    }, onError: (e) {
      debugPrint("Firestore stream error: $e");
    });
  }

  Future<void> updateUser(String id, Map<String, dynamic> data) async {
    try {
      _setLoading(true);

      await _firestore.collection('users').doc(id).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Update error: $e");
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      _setLoading(true);

      await _firestore.collection('users').doc(id).delete();
    } catch (e) {
      debugPrint("Delete error: $e");
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}
