// lib/controllers/lesson_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';
import '../models/lesson_model.dart';

class LessonController {
  final String courseId;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  
  LessonController(this.courseId);

  Stream<List<Lesson>> listenLessons() {
    return _firestore
        .collection('lessons')
        .where('courseId', isEqualTo: courseId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Lesson.fromFirestore(doc)).toList());
  }

  Future<String> addLesson({
    required String title,
    required String type,
    required bool preview,
    File? file,
  }) async {
    String? fileUrl;
    String? fileName;

    if (file != null) {
      final ext = file.path.split('.').last;
      final supaFileName = '${const Uuid().v4()}.$ext';
      
      final ref = _storage.ref().child('lessons/$supaFileName');
      await ref.putFile(file);
      fileUrl = await ref.getDownloadURL();
      fileName = file.path.split('/').last;
    }

    final docRef = await _firestore.collection('lessons').add({
      'courseId': courseId,
      'title': title,
      'type': type,
      'preview': preview,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': null,
    });

    return docRef.id;
  }

  Future<void> updateLesson({
    required String id,
    required String title,
    required String type,
    required bool preview,
    File? file,
  }) async {
    final lessonDoc = await _firestore.collection('lessons').doc(id).get();
    if (!lessonDoc.exists) throw Exception('Leçon introuvable');

    final lessonData = lessonDoc.data()!;
    String? fileUrl = lessonData['fileUrl'];
    String? fileName = lessonData['fileName'];

    if (file != null) {
      // Delete old file if exists
      if (fileUrl != null) {
        try {
          final oldRef = _storage.refFromURL(fileUrl);
          await oldRef.delete();
        } catch (e) {
          // Ignore error if file doesn't exist
        }
      }

      final ext = file.path.split('.').last;
      final supaFileName = '${const Uuid().v4()}.$ext';
      final ref = _storage.ref().child('lessons/$supaFileName');
      await ref.putFile(file);
      fileUrl = await ref.getDownloadURL();
      fileName = file.path.split('/').last;
    }

    await _firestore.collection('lessons').doc(id).update({
      'title': title,
      'type': type,
      'preview': preview,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteLesson(String id) async {
    final lessonDoc = await _firestore.collection('lessons').doc(id).get();
    if (!lessonDoc.exists) return;

    final lessonData = lessonDoc.data()!;
    final fileUrl = lessonData['fileUrl'];

    if (fileUrl != null) {
      try {
        final ref = _storage.refFromURL(fileUrl);
        await ref.delete();
      } catch (e) {
        // Ignore error if file doesn't exist
      }
    }

    await _firestore.collection('lessons').doc(id).delete();
  }
}
