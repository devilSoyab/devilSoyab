import 'package:flutter/material.dart';

class NoteFilters extends StatefulWidget {
  final Future<void> Function(String search, String uploader) onApply;

  const NoteFilters({super.key, required this.onApply});

  @override
  State<NoteFilters> createState() => _NoteFiltersState();
}

class _NoteFiltersState extends State<NoteFilters> {
  final _searchController = TextEditingController();
  final _uploaderController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _uploaderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Search by title',
              prefixIcon: Icon(Icons.search),
            ),
            onSubmitted: (_) =>
                widget.onApply(_searchController.text, _uploaderController.text),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _uploaderController,
            decoration: const InputDecoration(
              labelText: 'Filter by uploader email',
              prefixIcon: Icon(Icons.filter_alt_outlined),
            ),
            onSubmitted: (_) =>
                widget.onApply(_searchController.text, _uploaderController.text),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              children: [
                TextButton(
                  onPressed: () async {
                    _searchController.clear();
                    _uploaderController.clear();
                    await widget.onApply('', '');
                  },
                  child: const Text('Clear'),
                ),
                FilledButton(
                  onPressed: () =>
                      widget.onApply(_searchController.text, _uploaderController.text),
                  child: const Text('Apply'),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
