import 'package:flutter/foundation.dart';
import '../models/stone_material.dart';

enum MatViewMode { list, add, edit }

class MaterialsProvider extends ChangeNotifier {
  List<StoneMaterial> _materials = StoneMaterial.samples;
  MatViewMode _matView = MatViewMode.list;
  String? _editingId;
  String _searchQuery = '';
  String _categoryFilter = 'Wszystkie';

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

  void addMaterial(StoneMaterial m) {
    _materials = [..._materials, m];
    notifyListeners();
  }

  void updateMaterial(StoneMaterial updated) {
    _materials =
        _materials.map((m) => m.id == updated.id ? updated : m).toList();
    notifyListeners();
  }

  void deleteMaterial(String id) {
    _materials = _materials.where((m) => m.id != id).toList();
    notifyListeners();
  }

  StoneMaterial? findByName(String name) {
    try {
      return _materials.firstWhere(
          (m) => m.name.toLowerCase() == name.toLowerCase());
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
}
