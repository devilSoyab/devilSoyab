import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/note_model.dart';
import '../services/file_service.dart';

class NoteDetailScreen extends StatefulWidget {
  final NoteModel note;

  const NoteDetailScreen({super.key, required this.note});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  bool _downloading = false;

  Future<void> _downloadAndOpen() async {
    setState(() => _downloading = true);
    try {
      final localPath = await FileService.instance.downloadToDevice(
        url: widget.note.fileUrl,
        fileName: widget.note.fileName,
      );
      await FileService.instance.openLocalFile(localPath);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Downloaded to: $localPath')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Download failed: $e')));
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    return Scaffold(
      appBar: AppBar(title: const Text('Note Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(note.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(note.description),
            const SizedBox(height: 16),
            Text('Uploader: ${note.uploaderEmail}'),
            Text('Uploaded: ${DateFormat.yMMMd().add_jm().format(note.createdAt)}'),
            Text('File: ${note.fileName}'),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _downloading ? null : _downloadAndOpen,
              icon: _downloading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download),
              label: const Text('Download / View'),
            ),
          ],
        ),
      ),
    );
  }
}
