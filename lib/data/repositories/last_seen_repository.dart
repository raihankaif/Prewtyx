import 'package:prewtyx/data/services/local_storage_service.dart';
import 'package:prewtyx/domain/models/last_seen_bookmark.dart';

/// Single source of truth for the user's Last Seen / Saved Progress bookmark.
class LastSeenRepository {
  LastSeenRepository(this._storage);

  final LocalStorageService _storage;

  Future<LastSeenBookmark?> getLastSeen() async {
    final raw = await _storage.loadLastSeen();
    if (raw == null) return null;
    final bookmark = LastSeenBookmark.fromJson(raw);
    if (bookmark.url.isEmpty || bookmark.sourceName.isEmpty) {
      return null;
    }
    return bookmark;
  }

  Future<void> saveLastSeen(LastSeenBookmark bookmark) async {
    await _storage.saveLastSeen(bookmark.toJson());
  }

  Future<void> clearLastSeen() async {
    await _storage.saveLastSeen(null);
  }
}
