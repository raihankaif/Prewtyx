import 'package:prewtyx/data/services/local_storage_service.dart';
import 'package:prewtyx/domain/models/app_settings.dart';

/// Single source of truth for application settings.
class SettingsRepository {
  SettingsRepository(this._storage);

  final LocalStorageService _storage;

  Future<AppSettings> getSettings() async {
    final raw = await _storage.loadSettings();
    if (raw == null) {
      return const AppSettings();
    }
    return AppSettings.fromJson(raw);
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _storage.saveSettings(settings.toJson());
  }
}
