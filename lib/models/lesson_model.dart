import 'package:cloud_firestore/cloud_firestore.dart';

class Lesson {
  final String id;
  final String courseId;
  final String title;
  final String type;
  final bool preview;
  final String? fileUrl;
  final String? fileName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Lesson({
    required this.id,
    required this.courseId,
    required this.title,
    required this.type,
    this.preview = false,
    this.fileUrl,
    this.fileName,
    this.createdAt,
    this.updatedAt,
  });

  factory Lesson.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Lesson(
      id: doc.id,
      courseId: data['courseId'] ?? '',
      title: data['title'] ?? '',
      type: data['type'] ?? 'video',
      preview: data['preview'] ?? false,
      fileUrl: data['fileUrl'],
      fileName: data['fileName'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'title': title,
      'type': type,
      'preview': preview,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'updatedAt': updatedAt,
    };
  }
}
