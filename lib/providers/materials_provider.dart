import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/stone_material.dart';

enum MatViewMode { list, add, edit }

class MaterialsProvider extends ChangeNotifier {
  List<StoneMaterial> _materials = [];
  bool _loaded = false;
  MatViewMode _matView = MatViewMode.list;
  String? _editingId;
  String _searchQuery = '';
  String _categoryFilter = 'Wszystkie';
  StreamSubscription? _sub;

  MaterialsProvider() {
    _init();
  }

  bool get loaded => _loaded;
  List<StoneMaterial> get all => List.unmodifiable(_materials);
  MatViewMode get matView => _matView;
  String? get editingId => _editingId;
  String get searchQuery => _searchQuery;
  String get categoryFilter => _categoryFilter;

  StoneMaterial? get editingMaterial {
    if (_editingId == null) return null;
    try {
      return _materials.firstWhere((m) => m.id == _editingId);
    } catch (_) {
      return null;
    }
  }

  List<StoneMaterial> get filtered => _materials.where((m) {
        final matchesCat =
            _categoryFilter == 'Wszystkie' || m.category == _categoryFilter;
        final s = _searchQuery.toLowerCase();
        final matchesSearch = s.isEmpty ||
            m.name.toLowerCase().contains(s) ||
            m.code.toLowerCase().contains(s) ||
            m.country.toLowerCase().contains(s);
        return matchesCat && matchesSearch;
      }).toList();

  List<String> get categories {
    final cats = _materials.map((m) => m.category).toSet().toList()..sort();
    return ['Wszystkie', ...cats];
  }

  void _init() {
    try {
      _sub = FirebaseFirestore.instance
          .collection('materials')
          .snapshots()
          .listen(
        (snap) {
          _materials = snap.docs
              .map((d) => StoneMaterial.fromMap(d.id, d.data()))
              .toList();
          if (_materials.isEmpty) _seedSamples();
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
    _materials = StoneMaterial.samples;
    _loaded = true;
    notifyListeners();
  }

  // Write sample data to Firestore on first run (empty collection)
  Future<void> _seedSamples() async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      for (final m in StoneMaterial.samples) {
        batch.set(
          FirebaseFirestore.instance.collection('materials').doc(m.id),
          m.toMap(),
        );
      }
      await batch.commit();
    } catch (_) {
      _materials = StoneMaterial.samples;
      notifyListeners();
    }
  }

  void setMatView(MatViewMode mode, {String? editingId}) {
    _matView = mode;
    _editingId = editingId;
    notifyListeners();
  }

  void setSearch(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setCategory(String c) {
    _categoryFilter = c;
    notifyListeners();
  }

  Future<void> addMaterial(StoneMaterial m) async {
    try {
      await FirebaseFirestore.instance
          .collection('materials')
          .doc(m.id)
          .set(m.toMap());
    } catch (_) {
      _materials = [..._materials, m];
      notifyListeners();
    }
  }

  Future<void> updateMaterial(StoneMaterial updated) async {
    try {
      await FirebaseFirestore.instance
          .collection('materials')
          .doc(updated.id)
          .update(updated.toMap());
    } catch (_) {
      _materials =
          _materials.map((m) => m.id == updated.id ? updated : m).toList();
      notifyListeners();
    }
  }

  Future<void> deleteMaterial(String id) async {
    try {
      await FirebaseFirestore.instance
          .collection('materials')
          .doc(id)
          .delete();
    } catch (_) {
      _materials = _materials.where((m) => m.id != id).toList();
      notifyListeners();
    }
  }

  StoneMaterial? findByName(String name) {
    try {
      return _materials
          .firstWhere((m) => m.name.toLowerCase() == name.toLowerCase());
    } catch (_) {
      return null;
    }
  }

  StoneMaterial? findById(String id) {
    try {
      return _materials.firstWhere((m) => m.id == id);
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
