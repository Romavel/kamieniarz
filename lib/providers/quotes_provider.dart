import 'package:flutter/foundation.dart';
import '../models/quote.dart';

class QuotesProvider extends ChangeNotifier {
  List<Quote> _quotes = Quote.samples;
  String _searchQuery = '';
  String _categoryFilter = 'Wszystkie';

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

  // Stats for current period (all sample data treated as "this month")
  int get totalThisMonth => _quotes.length;

  int get acceptedThisMonth =>
      _quotes.where((q) => q.status == 'Zaakceptowana').length;

  int get pendingCount =>
      _quotes.where((q) => q.status == 'Oczekuje').length;

  int get avgValue => _quotes.isEmpty
      ? 0
      : (_quotes.fold(0, (s, q) => s + q.value) / _quotes.length).round();

  double get acceptedPercent => totalThisMonth == 0
      ? 0
      : acceptedThisMonth / totalThisMonth * 100;

  int get totalValue => _quotes.fold(0, (s, q) => s + q.value);

  void setSearch(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setCategory(String c) {
    _categoryFilter = c;
    notifyListeners();
  }

  void addQuote(Quote q) {
    _quotes = [..._quotes, q];
    notifyListeners();
  }

  void updateQuote(Quote updated) {
    _quotes = _quotes.map((q) => q.id == updated.id ? updated : q).toList();
    notifyListeners();
  }

  void deleteQuote(String id) {
    _quotes = _quotes.where((q) => q.id != id).toList();
    notifyListeners();
  }

  Quote? findById(String id) {
    try {
      return _quotes.firstWhere((q) => q.id == id);
    } catch (_) {
      return null;
    }
  }
}
