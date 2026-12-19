import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prewtyx/data/services/ad_shield_service.dart';
import 'package:prewtyx/data/services/domain_guard_service.dart';
import 'package:prewtyx/domain/models/last_seen_bookmark.dart';
import 'package:prewtyx/domain/models/movie_source.dart';
import 'package:prewtyx/ui/core/constants/app_assets.dart';
import 'package:prewtyx/ui/core/constants/developer_credits.dart';
import 'package:prewtyx/ui/core/l10n/app_localizations.dart';
import 'package:prewtyx/ui/features/home/view_models/home_view_model.dart';
import 'package:prewtyx/ui/features/home/views/home_screen.dart';
import 'package:prewtyx/ui/features/last_seen/views/last_seen_screen.dart';
import 'package:prewtyx/ui/features/settings/view_models/settings_view_model.dart';
import 'package:prewtyx/ui/features/settings/views/settings_screen.dart';
import 'package:prewtyx/ui/features/source_editor/views/source_editor_screen.dart';
import 'package:prewtyx/ui/features/webview/views/webview_screen.dart';

/// Root application shell with startup Material 3 loading state, top bar
/// attribution, and 3-item bottom navigation (Home, Add, Settings).
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.homeViewModel,
    required this.settingsViewModel,
    required this.adShieldService,
    required this.domainGuardService,
  });

  final HomeViewModel homeViewModel;
  final SettingsViewModel settingsViewModel;
  final AdShieldService adShieldService;
  final DomainGuardService domainGuardService;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  void _openSourceInWebView(MovieSource source, {String? initialUrl}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListenableBuilder(
          listenable: widget.settingsViewModel,
          builder: (context, _) => WebViewScreen(
            source: source,
            initialUrl: initialUrl,
            settings: widget.settingsViewModel.settings,
            adShieldService: widget.adShieldService,
            domainGuardService: widget.domainGuardService,
            onSaveLastSeen: widget.homeViewModel.saveLastSeen,
            onSelectTab: (index) {
              if (mounted) {
                setState(() => _currentIndex = index);
              }
            },
          ),
        ),
      ),
    );
  }

  void _resumeLastSeen(LastSeenBookmark bookmark) {
    final matching = widget.homeViewModel.allSources.where(
      (s) => s.id == bookmark.sourceId,
    );
    final source = matching.isNotEmpty
        ? matching.first
        : MovieSource(
            id: bookmark.sourceId,
            name: bookmark.sourceName,
            url: bookmark.url,
            logoUrl: '',
          );
    _openSourceInWebView(source, initialUrl: bookmark.url);
  }

  Future<void> _openEditSource(MovieSource source) async {
    final l10n = AppLocalizations.of(context);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(l10n.editSourceTitle),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          body: SourceEditorScreen(
            initialSource: source,
            onCancel: () => Navigator.of(context).pop(),
            onSave: (updated) async {
              await widget.homeViewModel.updateSource(updated);
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.homeViewModel,
        widget.settingsViewModel,
      ]),
      builder: (context, _) {
        final isInitializing = widget.homeViewModel.isLoading ||
            widget.settingsViewModel.isLoading;

        if (isInitializing) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      AppAssets.appIcon,
                      width: 72,
                      height: 72,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.movie_outlined,
                        size: 64,
                        color: Color(0xFF31323B),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const CircularProgressIndicator(),
                ],
              ),
            ),
          );
        }

        final colorScheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;

        return Scaffold(
          appBar: _buildAppBar(colorScheme, textTheme, l10n),
          body: IndexedStack(
            index: _currentIndex,
            children: [
              HomeScreen(
                viewModel: widget.homeViewModel,
                onOpenSource: _openSourceInWebView,
                onEditSource: _openEditSource,
              ),
              SourceEditorScreen(
                onSave: (source) async {
                  final messenger = ScaffoldMessenger.of(context);
                  final addedText = l10n.addedSourceMessage(source.name);
                  await widget.homeViewModel.addSource(source);
                  if (!mounted) return;
                  setState(() => _currentIndex = 0);
                  messenger.showSnackBar(
                    SnackBar(content: Text(addedText)),
                  );
                },
              ),
              LastSeenScreen(
                viewModel: widget.homeViewModel,
                onResumeBookmark: _resumeLastSeen,
              ),
              SettingsScreen(
                viewModel: widget.settingsViewModel,
                currentSources: widget.homeViewModel.allSources,
                onRestoreSources: widget.homeViewModel.replaceAllSources,
              ),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.7),
                ),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _currentIndex,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (index) {
                setState(() => _currentIndex = index);
              },
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined, size: 22),
                  selectedIcon: const Icon(Icons.home, size: 22),
                  label: l10n.navHome,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.add_circle_outline, size: 22),
                  selectedIcon: const Icon(Icons.add_circle, size: 22),
                  label: l10n.navAdd,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.bookmark_border_rounded, size: 22),
                  selectedIcon: const Icon(Icons.bookmark_rounded, size: 22),
                  label: l10n.navLastSeen,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined, size: 22),
                  selectedIcon: const Icon(Icons.settings, size: 22),
                  label: l10n.navSettings,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations l10n,
  ) {
    if (_currentIndex == 3) {
      return AppBar(
        titleSpacing: 16,
        title: Text(
          l10n.settingsTitle,
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
      );
    }

    if (_currentIndex == 2) {
      return AppBar(
        titleSpacing: 16,
        title: Text(
          l10n.lastSeen,
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
      );
    }

    return AppBar(
      titleSpacing: 16,
      toolbarHeight: 68,
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 38,
            height: 38,
            child: SvgPicture.asset(
              AppAssets.headerLogoSvg,
              width: 38,
              height: 38,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DeveloperCredits.appTitle,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.headerTagline,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (_currentIndex == 0)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: widget.homeViewModel.isSearchExpanded
                  ? l10n.closeSearchTooltip
                  : l10n.searchSourcesTooltip,
              icon: Icon(
                widget.homeViewModel.isSearchExpanded
                    ? Icons.close
                    : Icons.search,
              ),
              onPressed: widget.homeViewModel.toggleSearch,
            ),
          ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(
          height: 1,
          color: colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}
