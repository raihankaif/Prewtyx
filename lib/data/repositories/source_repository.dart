import 'package:prewtyx/data/services/local_storage_service.dart';
import 'package:prewtyx/domain/models/movie_source.dart';

/// Single source of truth for unified movie sources.
class SourceRepository {
  SourceRepository(this._storage);

  final LocalStorageService _storage;

  static const List<MovieSource> _defaultSources = <MovieSource>[
    MovieSource(
      id: 'default-movieboxhd',
      name: 'MovieBoxHD',
      url: 'https://movieboxhd.net/',
      logoUrl: 'https://movieboxhd.net/favicon.ico',
    ),
    MovieSource(
      id: 'default-movielinkbd',
      name: 'MovieLinkBD',
      url: 'https://movielinkbd.tv/',
      logoUrl: 'https://movielinkbd.tv/favicon.ico',
    ),
    MovieSource(
      id: 'default-hdhub4u',
      name: 'HDHub4u',
      url: 'https://new18.hdhub4u.cl/',
      logoUrl: 'https://new18.hdhub4u.cl/favicon.ico',
    ),
    MovieSource(
      id: 'default-shemaroome',
      name: 'ShemarooMe',
      url: 'https://www.shemaroome.com/',
      logoUrl: 'https://www.shemaroome.com/favicon.ico',
    ),
    MovieSource(
      id: 'default-flixhub',
      name: 'FlixHub',
      url: 'https://flixhub.net/',
      logoUrl: 'https://flixhub.net/favicon.ico',
    ),
    MovieSource(
      id: 'default-moviehaat',
      name: 'MovieHaat',
      url: 'https://moviehaat.net/',
      logoUrl: 'https://moviehaat.net/favicon.ico',
    ),
    MovieSource(
      id: 'default-moviemazic',
      name: 'MovieMazic',
      url: 'http://moviemazic.xyz/',
      logoUrl: 'http://moviemazic.xyz/favicon.ico',
    ),
    MovieSource(
      id: 'default-ftpbd',
      name: 'FTPBD',
      url: 'https://www.ftpbd.net/',
      logoUrl: 'https://www.ftpbd.net/favicon.ico',
    ),
    MovieSource(
      id: 'default-viki',
      name: 'Viki',
      url: 'https://www.viki.com/',
      logoUrl: 'https://www.viki.com/favicon.ico',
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
