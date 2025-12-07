import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'dart:typed_data';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<Map<String, String>> uploadFile(File file, String folder) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
      final ref = _storage.ref().child('$folder/$fileName');
      
      await ref.putFile(file);
      final downloadUrl = await ref.getDownloadURL();
      
      return {
        'fileUrl': downloadUrl,
        'fileName': file.path.split('/').last,
      };
    } catch (e) {
      throw Exception('Erreur lors du téléchargement: $e');
    }
  }

  Future<void> deleteFile(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      await ref.delete();
    } catch (e) {
      throw Exception('Erreur lors de la suppression: $e');
    }
  }

  Future<String> uploadBytes(List<int> bytes, String folder, String fileName) async {
    try {
      final ref = _storage.ref().child('$folder/$fileName');
      await ref.putData(bytes as Uint8List);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Erreur lors du téléchargement: $e');
    }
  }
}