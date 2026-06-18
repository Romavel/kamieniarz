import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/monument.dart';

enum MonViewMode { list, detail }

class MonumentsProvider extends ChangeNotifier {
  List<Monument> _monuments = [];
  bool _loaded = false;
  MonViewMode _viewMode = MonViewMode.list;
  String? _selectedId;
  String _searchQuery = '';
  String _typeFilter = 'Wszystkie';
  StreamSubscription? _sub;

  MonumentsProvider() {
    _init();
  }

  bool get loaded => _loaded;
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

  void _init() {
    try {
      _sub = FirebaseFirestore.instance
          .collection('monuments')
          .snapshots()
          .listen(
        (snap) {
          _monuments = snap.docs
              .map((d) => Monument.fromMap(d.id, d.data()))
              .toList();
          if (_monuments.isEmpty) _seedSamples();
          _loaded = true;
          notifyListeners();
        },
        onError: (_) => _fallback(),
      );
    } catch (_) {
      _fallback();
    }
  }

  void _fallback() {
    _monuments = Monument.samples;
    _loaded = true;
    notifyListeners();
  }

  Future<void> _seedSamples() async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      for (final m in Monument.samples) {
        batch.set(
          FirebaseFirestore.instance
              .collection('monuments')
              .doc(m.exhibitId),
          m.toMap(),
        );
      }
      await batch.commit();
    } catch (_) {
      _monuments = Monument.samples;
      notifyListeners();
    }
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

  Future<void> addMonument(Monument m) async {
    try {
      await FirebaseFirestore.instance
          .collection('monuments')
          .doc(m.exhibitId)
          .set(m.toMap());
    } catch (_) {
      _monuments = [..._monuments, m];
      notifyListeners();
    }
  }

  Future<void> updateMonument(Monument updated) async {
    try {
      await FirebaseFirestore.instance
          .collection('monuments')
          .doc(updated.exhibitId)
          .update(updated.toMap());
    } catch (_) {
      _monuments = _monuments
          .map((m) => m.exhibitId == updated.exhibitId ? updated : m)
          .toList();
      notifyListeners();
    }
  }

  Future<void> deleteMonument(String exhibitId) async {
    try {
      await FirebaseFirestore.instance
          .collection('monuments')
          .doc(exhibitId)
          .delete();
    } catch (_) {
      _monuments =
          _monuments.where((m) => m.exhibitId != exhibitId).toList();
      notifyListeners();
    }
  }

  Monument? findById(String exhibitId) {
    try {
      return _monuments.firstWhere((m) => m.exhibitId == exhibitId);
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
