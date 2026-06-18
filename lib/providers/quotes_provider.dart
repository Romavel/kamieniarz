import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quote.dart';

class QuotesProvider extends ChangeNotifier {
  List<Quote> _quotes = [];
  bool _loaded = false;
  String _searchQuery = '';
  String _categoryFilter = 'Wszystkie';
  StreamSubscription? _sub;

  QuotesProvider() {
    _init();
  }

  bool get loaded => _loaded;

  List<Quote> get filtered => _quotes.where((q) {
        final matchesCat =
            _categoryFilter == 'Wszystkie' || q.category == _categoryFilter;
        final s = _searchQuery.toLowerCase();
        final matchesSearch = s.isEmpty ||
            q.client.toLowerCase().contains(s) ||
            q.id.toLowerCase().contains(s);
        return matchesCat && matchesSearch;
      }).toList();

  List<Quote> get all => List.unmodifiable(_quotes);
  String get searchQuery => _searchQuery;
  String get categoryFilter => _categoryFilter;

  int get totalThisMonth => _quotes.length;
  int get acceptedThisMonth =>
      _quotes.where((q) => q.status == 'Zaakceptowana').length;
  int get pendingCount => _quotes.where((q) => q.status == 'Oczekuje').length;
  int get avgValue => _quotes.isEmpty
      ? 0
      : (_quotes.fold(0, (s, q) => s + q.value) / _quotes.length).round();
  double get acceptedPercent =>
      totalThisMonth == 0 ? 0 : acceptedThisMonth / totalThisMonth * 100;
  int get totalValue => _quotes.fold(0, (s, q) => s + q.value);

  void _init() {
    try {
      _sub = FirebaseFirestore.instance
          .collection('quotes')
          .orderBy('date', descending: true)
          .snapshots()
          .listen(
        (snap) {
          _quotes = snap.docs
              .map((d) => Quote.fromMap(d.id, d.data()))
              .toList();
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
    _quotes = Quote.samples;
    _loaded = true;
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

  Future<void> addQuote(Quote q) async {
    try {
      await FirebaseFirestore.instance
          .collection('quotes')
          .doc(q.id)
          .set(q.toMap());
    } catch (_) {
      _quotes = [..._quotes, q];
      notifyListeners();
    }
  }

  Future<void> updateQuote(Quote updated) async {
    try {
      await FirebaseFirestore.instance
          .collection('quotes')
          .doc(updated.id)
          .update(updated.toMap());
    } catch (_) {
      _quotes =
          _quotes.map((q) => q.id == updated.id ? updated : q).toList();
      notifyListeners();
    }
  }

  Future<void> deleteQuote(String id) async {
    try {
      await FirebaseFirestore.instance.collection('quotes').doc(id).delete();
    } catch (_) {
      _quotes = _quotes.where((q) => q.id != id).toList();
      notifyListeners();
    }
  }

  Quote? findById(String id) {
    try {
      return _quotes.firstWhere((q) => q.id == id);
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
