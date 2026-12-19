import 'package:prewtyx/data/services/local_storage_service.dart';
import 'package:prewtyx/domain/models/last_seen_bookmark.dart';

/// Single source of truth for the user's Last Seen / Saved Progress list.
class LastSeenRepository {
  LastSeenRepository(this._storage);

  static const int maxEntries = 40;

  final LocalStorageService _storage;

  Future<List<LastSeenBookmark>> getSavedBookmarks() async {
    final raw = await _storage.loadLastSeenList();
    return raw
        .map(LastSeenBookmark.fromJson)
        .where((b) => b.url.isNotEmpty && b.sourceName.isNotEmpty)
        .toList();
  }

  Future<List<LastSeenBookmark>> saveBookmark(LastSeenBookmark bookmark) async {
    final current = await getSavedBookmarks();
    final normalizedUrl = _normalizeUrlKey(bookmark.url);
    final updated = <LastSeenBookmark>[
      bookmark,
      ...current.where(
        (item) => _normalizeUrlKey(item.url) != normalizedUrl,
      ),
    ];
    if (updated.length > maxEntries) {
      updated.removeRange(maxEntries, updated.length);
    }
    await _storage.saveLastSeenList(
      updated.map((b) => b.toJson()).toList(),
    );
    return updated;
  }

  Future<List<LastSeenBookmark>> deleteBookmark(
    LastSeenBookmark bookmark,
  ) async {
    final current = await getSavedBookmarks();
    final normalizedUrl = _normalizeUrlKey(bookmark.url);
    final updated = current
        .where(
          (item) =>
              !(item.sourceId == bookmark.sourceId &&
                  _normalizeUrlKey(item.url) == normalizedUrl),
        )
        .toList();
    await _storage.saveLastSeenList(
      updated.map((b) => b.toJson()).toList(),
    );
    return updated;
  }

  Future<void> clearAll() async {
    await _storage.saveLastSeenList(const <Map<String, dynamic>>[]);
  }

  String _normalizeUrlKey(String url) {
    final trimmed = url.trim();
    if (trimmed.endsWith('/') && trimmed.length > 1) {
      return trimmed.substring(0, trimmed.length - 1).toLowerCase();
    }
    return trimmed.toLowerCase();
  }
}
