import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<({String fileUrl, String storagePath})> uploadNoteFile({
    required File file,
    required String uid,
    required String fileName,
  }) async {
    final safeName = fileName.replaceAll(' ', '_');
    final storagePath = 'notes/$uid/${DateTime.now().millisecondsSinceEpoch}_$safeName';
    final ref = _storage.ref().child(storagePath);
    await ref.putFile(file);
    final fileUrl = await ref.getDownloadURL();
    return (fileUrl: fileUrl, storagePath: storagePath);
  }

  Future<void> deleteFile(String storagePath) async {
    await _storage.ref().child(storagePath).delete();
  }
}
