import 'package:cloud_firestore/cloud_firestore.dart';

class NoteModel {
  final String id;
  final String title;
  final String description;
  final String uploaderId;
  final String uploaderEmail;
  final String fileUrl;
  final String fileName;
  final String storagePath;
  final DateTime createdAt;

  const NoteModel({
    required this.id,
    required this.title,
    required this.description,
    required this.uploaderId,
    required this.uploaderEmail,
    required this.fileUrl,
    required this.fileName,
    required this.storagePath,
    required this.createdAt,
  });

  factory NoteModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return NoteModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      uploaderId: data['uploaderId'] as String? ?? '',
      uploaderEmail: data['uploaderEmail'] as String? ?? '',
      fileUrl: data['fileUrl'] as String? ?? '',
      fileName: data['fileName'] as String? ?? '',
      storagePath: data['storagePath'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'uploaderId': uploaderId,
      'uploaderEmail': uploaderEmail,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'storagePath': storagePath,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
