import 'package:material_ui/material_ui.dart';
import 'package:prewtyx/data/repositories/last_seen_repository.dart';
import 'package:prewtyx/data/repositories/settings_repository.dart';
import 'package:prewtyx/data/repositories/source_repository.dart';
import 'package:prewtyx/data/services/ad_shield_service.dart';
import 'package:prewtyx/data/services/domain_guard_service.dart';
import 'package:prewtyx/data/services/local_storage_service.dart';
import 'package:prewtyx/data/services/source_backup_service.dart';
import 'package:prewtyx/ui/core/constants/developer_credits.dart';
import 'package:prewtyx/ui/core/l10n/app_localizations.dart';
import 'package:prewtyx/ui/core/theme/app_theme.dart';
import 'package:prewtyx/ui/features/home/view_models/home_view_model.dart';
import 'package:prewtyx/ui/features/settings/view_models/settings_view_model.dart';
import 'package:prewtyx/ui/features/shell/views/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PrewtyxApp());
}

class PrewtyxApp extends StatefulWidget {
  const PrewtyxApp({super.key});

  @override
  State<PrewtyxApp> createState() => _PrewtyxAppState();
}

class _PrewtyxAppState extends State<PrewtyxApp> {
  late final LocalStorageService _storageService;
  late final SourceRepository _sourceRepository;
  late final LastSeenRepository _lastSeenRepository;
  late final SettingsRepository _settingsRepository;
  late final AdShieldService _adShieldService;
  late final DomainGuardService _domainGuardService;
  late final SourceBackupService _backupService;
  late final HomeViewModel _homeViewModel;
  late final SettingsViewModel _settingsViewModel;

  @override
  void initState() {
    super.initState();
    _storageService = LocalStorageService();
    _sourceRepository = SourceRepository(_storageService);
    _lastSeenRepository = LastSeenRepository(_storageService);
    _settingsRepository = SettingsRepository(_storageService);
    _adShieldService = AdShieldService();
    _domainGuardService = DomainGuardService();
    _backupService = SourceBackupService();

    _homeViewModel = HomeViewModel(_sourceRepository, _lastSeenRepository)
      ..loadSources();
    _settingsViewModel = SettingsViewModel(
      settingsRepository: _settingsRepository,
      adShieldService: _adShieldService,
      backupService: _backupService,
    )..loadSettings();
  }

  @override
  void dispose() {
    _homeViewModel.dispose();
    _settingsViewModel.dispose();
    _adShieldService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settingsViewModel,
      builder: (context, _) {
        final settings = _settingsViewModel.settings;
        return MaterialApp(
          title: DeveloperCredits.appTitle,
          debugShowCheckedModeBanner: false,
          locale: settings.language.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          themeMode: settings.themeMode,
          theme: AppTheme.buildTheme(
            brightness: Brightness.light,
            seedColor: settings.accentColor,
          ),
          darkTheme: AppTheme.buildTheme(
            brightness: Brightness.dark,
            seedColor: settings.accentColor,
          ),
          home: AppShell(
            homeViewModel: _homeViewModel,
            settingsViewModel: _settingsViewModel,
            adShieldService: _adShieldService,
            domainGuardService: _domainGuardService,
          ),
        );
      },
    );
  }
}
