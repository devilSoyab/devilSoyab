import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/note_model.dart';
import 'storage_service.dart';

class NoteService {
  NoteService._();
  static final NoteService instance = NoteService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _notesRef =>
      _firestore.collection('notes');

  Future<void> addNote({
    required String title,
    required String description,
    required String fileUrl,
    required String fileName,
    required String storagePath,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('You must be logged in to upload notes.');
    }

    final note = NoteModel(
      id: '',
      title: title,
      description: description,
      uploaderId: user.uid,
      uploaderEmail: user.email ?? 'unknown@example.com',
      fileUrl: fileUrl,
      fileName: fileName,
      storagePath: storagePath,
      createdAt: DateTime.now(),
    );

    final map = note.toMap();
    map['titleLower'] = title.toLowerCase();
    await _notesRef.add(map);
  }

  Future<({List<NoteModel> notes, DocumentSnapshot<Map<String, dynamic>>? lastDoc})>
      fetchNotesPage({
    int limit = 10,
    String searchTitle = '',
    String? uploaderFilter,
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
  }) async {
    Query<Map<String, dynamic>> query =
        _notesRef.orderBy('createdAt', descending: true);

    if (uploaderFilter != null && uploaderFilter.trim().isNotEmpty) {
      query = query.where('uploaderEmail', isEqualTo: uploaderFilter.trim());
    }

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snapshot = await query.limit(limit).get();
    var notes = snapshot.docs.map(NoteModel.fromDoc).toList();

    if (searchTitle.trim().isNotEmpty) {
      final q = searchTitle.trim().toLowerCase();
      notes = notes.where((n) => n.title.toLowerCase().contains(q)).toList();
    }

    final last = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
    return (notes: notes, lastDoc: last);
  }

  Future<void> deleteNote(NoteModel note) async {
    final user = _auth.currentUser;
    if (user == null || user.uid != note.uploaderId) {
      throw Exception('Only uploader can delete this note.');
    }

    await StorageService.instance.deleteFile(note.storagePath);
    await _notesRef.doc(note.id).delete();
  }
}
