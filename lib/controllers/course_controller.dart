// lib/controllers/course_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';

class CourseController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _coursesRef = 
      FirebaseFirestore.instance.collection('courses');

  Stream<List<Course>> listenCourses() {
    return _coursesRef.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Course.fromFirestore(doc)).toList());
  }

  Future<Course?> getCourse(String id) async {
    final doc = await _coursesRef.doc(id).get();
    if (!doc.exists) return null;
    return Course.fromFirestore(doc);
  }

  Future<String> addCourse(Course course) async {
    final docRef = await _coursesRef.add(course.toMap());
    return docRef.id;
  }

  Future<void> updateCourse(String id, Map<String, dynamic> data) async {
    await _coursesRef.doc(id).update(data);
  }

  Future<void> deleteCourse(String id) async {
    await _coursesRef.doc(id).delete();
  }
}