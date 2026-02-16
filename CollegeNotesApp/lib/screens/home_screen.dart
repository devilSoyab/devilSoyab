import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/note_model.dart';
import '../services/note_service.dart';
import '../widgets/note_card.dart';
import '../widgets/note_filters.dart';
import 'profile_screen.dart';
import 'upload_note_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<NoteModel> _notes = [];
  DocumentSnapshot<Map<String, dynamic>>? _lastDoc;
  bool _loading = false;
  bool _hasMore = true;
  String _search = '';
  String _uploader = '';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _applyFilters(String search, String uploader) async {
    _search = search;
    _uploader = uploader;
    await _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _notes.clear();
      _lastDoc = null;
      _hasMore = true;
    });
    await _fetchMore();
  }

  Future<void> _fetchMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);

    try {
      final result = await NoteService.instance.fetchNotesPage(
        limit: 10,
        searchTitle: _search,
        uploaderFilter: _uploader,
        startAfter: _lastDoc,
      );

      setState(() {
        _notes.addAll(result.notes);
        _lastDoc = result.lastDoc;
        _hasMore = result.notes.length == 10;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shared Notes'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Upload Note',
            icon: const Icon(Icons.upload_file_outlined),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UploadNoteScreen()),
              );
              await _refresh();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          NoteFilters(onApply: _applyFilters),
          Expanded(
            child: _notes.isEmpty && _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView.builder(
                      itemCount: _notes.length + 1,
                      itemBuilder: (context, index) {
                        if (index == _notes.length) {
                          if (!_hasMore) {
                            return const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(child: Text('No more notes')),
                            );
                          }
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: Center(
                              child: OutlinedButton(
                                onPressed: _loading ? null : _fetchMore,
                                child: _loading
                                    ? const CircularProgressIndicator()
                                    : const Text('Load more'),
                              ),
                            ),
                          );
                        }
                        return NoteCard(note: _notes[index], onDeleted: _refresh);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
