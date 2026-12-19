import 'package:flutter/foundation.dart';
import 'package:prewtyx/data/repositories/source_repository.dart';
import 'package:prewtyx/domain/models/movie_source.dart';

/// Manages unified movie sources and collapsible search state for Home.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._sourceRepository);

  final SourceRepository _sourceRepository;

  List<MovieSource> _sources = <MovieSource>[];
  String _searchQuery = '';
  bool _isSearchExpanded = false;
  bool _isLoading = true;

  bool get isLoading => _isLoading;
  bool get isSearchExpanded => _isSearchExpanded;
  String get searchQuery => _searchQuery;

  List<MovieSource> get allSources => List<MovieSource>.unmodifiable(_sources);

  List<MovieSource> get filteredSources {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return allSources;
    }
    return _sources
        .where((s) => s.name.toLowerCase().contains(query))
        .toList(growable: false);
  }

  Future<void> loadSources() async {
    _isLoading = true;
    notifyListeners();
    try {
      _sources = await _sourceRepository.getSources();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleSearch() {
    _isSearchExpanded = !_isSearchExpanded;
    if (!_isSearchExpanded) {
      _searchQuery = '';
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> addSource(MovieSource source) async {
    _sources = await _sourceRepository.addSource(source);
    notifyListeners();
  }

  Future<void> updateSource(MovieSource source) async {
    _sources = await _sourceRepository.updateSource(source);
    notifyListeners();
  }

  Future<void> deleteSource(String id) async {
    _sources = await _sourceRepository.deleteSource(id);
    notifyListeners();
  }

  Future<void> replaceAllSources(List<MovieSource> sources) async {
    _sources = await _sourceRepository.replaceAll(sources);
    notifyListeners();
  }
}
