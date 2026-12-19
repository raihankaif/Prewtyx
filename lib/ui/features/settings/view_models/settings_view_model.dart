import 'package:material_ui/material_ui.dart';
import 'package:prewtyx/data/repositories/settings_repository.dart';
import 'package:prewtyx/data/services/ad_shield_service.dart';
import 'package:prewtyx/data/services/source_backup_service.dart';
import 'package:prewtyx/domain/models/app_settings.dart';
import 'package:prewtyx/domain/models/movie_source.dart';

/// Manages application settings, Ad-Shield logs, and backup/restore actions.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    required this._settingsRepository,
    required this._adShieldService,
    required this._backupService,
  });

  final SettingsRepository _settingsRepository;
  final AdShieldService _adShieldService;
  final SourceBackupService _backupService;

  AppSettings _settings = const AppSettings();
  bool _isLoading = true;

  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;
  AdShieldService get adShieldService => _adShieldService;

  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();
    try {
      _settings = await _settingsRepository.getSettings();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _update(_settings.copyWith(themeMode: mode));
  }

  Future<void> setAccentColor(Color color) async {
    await _update(_settings.copyWith(accentColorValue: color.toARGB32()));
  }

  Future<void> setLanguage(AppLanguage language) async {
    await _update(_settings.copyWith(language: language));
  }

  Future<void> setShowNavbarInWebView(bool value) async {
    await _update(_settings.copyWith(showNavbarInWebView: value));
  }

  Future<void> setCrossDomainPrompt(bool value) async {
    await _update(_settings.copyWith(crossDomainPrompt: value));
  }

  Future<void> setAdShieldEnabled(bool value) async {
    await _update(_settings.copyWith(adShieldEnabled: value));
  }

  Future<bool> exportSources(List<MovieSource> sources) {
    return _backupService.exportToFile(sources);
  }

  Future<List<MovieSource>?> importSourcesFromFile() {
    return _backupService.importFromFile();
  }

  List<MovieSource> decodeBackupJson(String rawJson) {
    return _backupService.decodeSources(rawJson);
  }

  String encodeBackupJson(List<MovieSource> sources) {
    return _backupService.encodeSources(sources);
  }

  Future<void> _update(AppSettings next) async {
    if (_settings == next) return;
    _settings = next;
    notifyListeners();
    await _settingsRepository.saveSettings(next);
  }
}
