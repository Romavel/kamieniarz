import 'package:flutter/foundation.dart';
import '../models/monument.dart';

enum MonViewMode { list, detail }

class MonumentsProvider extends ChangeNotifier {
  List<Monument> _monuments = Monument.samples;
  MonViewMode _viewMode = MonViewMode.list;
  String? _selectedId;
  String _searchQuery = '';
  String _typeFilter = 'Wszystkie';

  List<Monument> get all => List.unmodifiable(_monuments);
  MonViewMode get viewMode => _viewMode;
  String? get selectedId => _selectedId;
  String get searchQuery => _searchQuery;
  String get typeFilter => _typeFilter;

  Monument? get selected {
    if (_selectedId == null) return null;
    try {
      return _monuments.firstWhere((m) => m.exhibitId == _selectedId);
    } catch (_) {
      return null;
    }
  }

  List<Monument> get filtered => _monuments.where((m) {
        final matchesType =
            _typeFilter == 'Wszystkie' || m.type == _typeFilter;
        final s = _searchQuery.toLowerCase();
        final matchesSearch = s.isEmpty ||
            m.name.toLowerCase().contains(s) ||
            m.exhibitId.toLowerCase().contains(s) ||
            m.mainMaterial.toLowerCase().contains(s);
        return matchesType && matchesSearch;
      }).toList();

  List<String> get types {
    final ts = _monuments.map((m) => m.type).toSet().toList()..sort();
    return ['Wszystkie', ...ts];
  }

  void setSelectedId(String? id) {
    _selectedId = id;
    _viewMode = id != null ? MonViewMode.detail : MonViewMode.list;
    notifyListeners();
  }

  void setViewMode(MonViewMode mode) {
    _viewMode = mode;
    if (mode == MonViewMode.list) _selectedId = null;
    notifyListeners();
  }

  void setSearch(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setTypeFilter(String t) {
    _typeFilter = t;
    notifyListeners();
  }

  void addMonument(Monument m) {
    _monuments = [..._monuments, m];
    notifyListeners();
  }

  void updateMonument(Monument updated) {
    _monuments = _monuments
        .map((m) => m.exhibitId == updated.exhibitId ? updated : m)
        .toList();
    notifyListeners();
  }

  void deleteMonument(String exhibitId) {
    _monuments = _monuments.where((m) => m.exhibitId != exhibitId).toList();
    notifyListeners();
  }

  Monument? findById(String exhibitId) {
    try {
      return _monuments.firstWhere((m) => m.exhibitId == exhibitId);
    } catch (_) {
      return null;
    }
  }
}
