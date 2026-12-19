import 'package:flutter/foundation.dart';
import 'package:prewtyx/data/repositories/last_seen_repository.dart';
import 'package:prewtyx/data/repositories/source_repository.dart';
import 'package:prewtyx/domain/models/last_seen_bookmark.dart';
import 'package:prewtyx/domain/models/movie_source.dart';

/// Manages unified movie sources, Last Seen bookmark, and collapsible search state.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._sourceRepository, [this._lastSeenRepository]);

  final SourceRepository _sourceRepository;
  final LastSeenRepository? _lastSeenRepository;

  List<MovieSource> _sources = <MovieSource>[];
  LastSeenBookmark? _lastSeen;
  String _searchQuery = '';
  bool _isSearchExpanded = false;
  bool _isLoading = true;

  bool get isLoading => _isLoading;
  bool get isSearchExpanded => _isSearchExpanded;
  String get searchQuery => _searchQuery;
  LastSeenBookmark? get lastSeen => _lastSeen;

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
      if (_lastSeenRepository != null) {
        _lastSeen = await _lastSeenRepository.getLastSeen();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveLastSeen(LastSeenBookmark bookmark) async {
    _lastSeen = bookmark;
    notifyListeners();
    await _lastSeenRepository?.saveLastSeen(bookmark);
  }

  Future<void> clearLastSeen() async {
    _lastSeen = null;
    notifyListeners();
    await _lastSeenRepository?.clearLastSeen();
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
