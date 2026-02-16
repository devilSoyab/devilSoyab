import 'package:flutter/material.dart';

class NoteQueryProvider extends ChangeNotifier {
  String _search = '';
  String _uploaderEmail = '';

  String get search => _search;
  String get uploaderEmail => _uploaderEmail;

  void setSearch(String value) {
    _search = value;
    notifyListeners();
  }

  void setUploaderFilter(String value) {
    _uploaderEmail = value;
    notifyListeners();
  }

  void clear() {
    _search = '';
    _uploaderEmail = '';
    notifyListeners();
  }
}
