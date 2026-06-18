import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_settings.dart';

class SettingsProvider extends ChangeNotifier {
  AppSettings _saved = AppSettings.defaults();
  AppSettings _current = AppSettings.defaults();
  bool _hasUnsavedChanges = false;

  static const _docPath = 'settings/app';

  SettingsProvider() {
    _load();
  }

  AppSettings get settings => _current;
  bool get hasUnsavedChanges => _hasUnsavedChanges;

  Future<void> _load() async {
    try {
      final doc = await FirebaseFirestore.instance.doc(_docPath).get();
      if (doc.exists && doc.data() != null) {
        _saved = AppSettings.fromMap(doc.data()!);
        _current = _saved;
        notifyListeners();
      }
    } catch (_) {
      // Keep defaults if Firestore not available
    }
  }

  void setField(String key, dynamic value) {
    final m = _current.toMap();
    m[key] = value;
    _current = AppSettings.fromMap(m);
    _hasUnsavedChanges = true;
    notifyListeners();
  }

  Future<void> save() async {
    _saved = _current;
    _hasUnsavedChanges = false;
    notifyListeners();
    try {
      await FirebaseFirestore.instance
          .doc(_docPath)
          .set(_current.toMap());
    } catch (_) {
      // Saved locally; Firestore write failed silently
    }
  }

  void discard() {
    _current = _saved;
    _hasUnsavedChanges = false;
    notifyListeners();
  }

  void reset() {
    _saved = AppSettings.defaults();
    _current = AppSettings.defaults();
    _hasUnsavedChanges = false;
    notifyListeners();
  }

  // Convenience getters
  String get companyName => _current.companyName;
  String get nip => _current.nip;
  String get phone => _current.phone;
  String get email => _current.email;
  double get letterKuta => _current.letterKuta;
  double get lampion => _current.lampion;
  double get kostkaGranit => _current.kostkaGranit;
  double get kostkaBetonowa => _current.kostkaBetonowa;
  double get kostkaPosypka => _current.kostkaPosypka;
  double get transportRate => _current.transportRate;
  double get fundamentRate => _current.fundamentRate;
  double get defaultMarkup => _current.defaultMarkup;
  double get vat => _current.vat;
}
