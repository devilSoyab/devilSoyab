import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/note_model.dart';
import '../screens/note_detail_screen.dart';
import '../services/note_service.dart';

class NoteCard extends StatelessWidget {
  final NoteModel note;
  final Future<void> Function() onDeleted;

  const NoteCard({super.key, required this.note, required this.onDeleted});

  Future<void> _confirmDelete(BuildContext context) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text('This will remove metadata and file from storage.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    try {
      await NoteService.instance.deleteNote(note);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Note deleted')));
      await onDeleted();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final canDelete = uid != null && uid == note.uploaderId;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => NoteDetailScreen(note: note)),
        ),
        title: Text(note.title),
        subtitle: Text(
          '${note.uploaderEmail}\n${DateFormat.yMMMd().format(note.createdAt)}',
        ),
        isThreeLine: true,
        trailing: canDelete
            ? IconButton(
                tooltip: 'Delete note',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context),
              )
            : const Icon(Icons.chevron_right),
      ),
    );
  }
}
