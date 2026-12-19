import 'package:prewtyx/data/services/local_storage_service.dart';
import 'package:prewtyx/domain/models/movie_source.dart';

/// Single source of truth for unified movie sources.
class SourceRepository {
  SourceRepository(this._storage);

  final LocalStorageService _storage;

  static const List<MovieSource> _defaultSources = <MovieSource>[
    MovieSource(
      id: 'default-cineby',
      name: 'Cineby',
      url: 'https://www.cineby.app',
      logoUrl: 'https://www.cineby.app/favicon.ico',
    ),
    MovieSource(
      id: 'default-fmovies',
      name: 'FMovies',
      url: 'https://fmoviesz.to',
      logoUrl: 'https://fmoviesz.to/favicon.ico',
    ),
    MovieSource(
      id: 'default-hianime',
      name: 'HiAnime',
      url: 'https://hianime.to',
      logoUrl: 'https://hianime.to/favicon.ico',
    ),
    MovieSource(
      id: 'default-vidsrc',
      name: 'VidSrc',
      url: 'https://vidsrc.to',
      logoUrl: 'https://vidsrc.to/favicon.ico',
    ),
  ];

  Future<List<MovieSource>> getSources() async {
    final initialized = await _storage.hasInitializedSources();
    if (!initialized) {
      await saveSources(_defaultSources);
      return List<MovieSource>.from(_defaultSources);
    }
    final raw = await _storage.loadSources();
    return raw
        .map(MovieSource.fromJson)
        .where((s) => s.id.isNotEmpty && s.name.isNotEmpty && s.url.isNotEmpty)
        .toList();
  }

  Future<void> saveSources(List<MovieSource> sources) async {
    await _storage.saveSources(sources.map((s) => s.toJson()).toList());
  }

  Future<List<MovieSource>> addSource(MovieSource source) async {
    final current = await getSources();
    final updated = <MovieSource>[...current, source];
    await saveSources(updated);
    return updated;
  }

  Future<List<MovieSource>> updateSource(MovieSource source) async {
    final current = await getSources();
    final updated = current
        .map((item) => item.id == source.id ? source : item)
        .toList();
    await saveSources(updated);
    return updated;
  }

  Future<List<MovieSource>> deleteSource(String id) async {
    final current = await getSources();
    final updated = current.where((item) => item.id != id).toList();
    await saveSources(updated);
    return updated;
  }

  Future<List<MovieSource>> replaceAll(List<MovieSource> sources) async {
    await saveSources(sources);
    return List<MovieSource>.from(sources);
  }
}
