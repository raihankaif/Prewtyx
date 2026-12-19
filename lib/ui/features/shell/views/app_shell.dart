import 'package:material_ui/material_ui.dart';
import 'package:prewtyx/data/services/ad_shield_service.dart';
import 'package:prewtyx/data/services/domain_guard_service.dart';
import 'package:prewtyx/domain/models/movie_source.dart';
import 'package:prewtyx/ui/core/constants/developer_credits.dart';
import 'package:prewtyx/ui/features/home/view_models/home_view_model.dart';
import 'package:prewtyx/ui/features/home/views/home_screen.dart';
import 'package:prewtyx/ui/features/settings/view_models/settings_view_model.dart';
import 'package:prewtyx/ui/features/settings/views/settings_screen.dart';
import 'package:prewtyx/ui/features/source_editor/views/source_editor_screen.dart';
import 'package:prewtyx/ui/features/webview/views/webview_screen.dart';

/// Root application shell with startup Material 3 loading state, top bar
/// attribution, and 3-item bottom navigation (Home, + Add, Settings).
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

  void _openSourceInWebView(MovieSource source) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListenableBuilder(
          listenable: widget.settingsViewModel,
          builder: (context, _) => WebViewScreen(
            source: source,
            settings: widget.settingsViewModel.settings,
            adShieldService: widget.adShieldService,
            domainGuardService: widget.domainGuardService,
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

  Future<void> _openEditSource(MovieSource source) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Edit Source'),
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
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/App-icon.png',
                      width: 72,
                      height: 72,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.movie_outlined,
                        size: 64,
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
          appBar: _buildAppBar(colorScheme, textTheme),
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
                  await widget.homeViewModel.addSource(source);
                  if (!mounted) return;
                  setState(() => _currentIndex = 0);
                  messenger.showSnackBar(
                    SnackBar(content: Text('Added "${source.name}".')),
                  );
                },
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
              onDestinationSelected: (index) {
                setState(() => _currentIndex = index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.add_circle_outline),
                  selectedIcon: Icon(Icons.add_circle),
                  label: '+ Add',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: 'Settings',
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
  ) {
    if (_currentIndex == 2) {
      return AppBar(
        titleSpacing: 16,
        title: Text(
          'Settings',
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
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              'assets/App-icon.png',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Icon(
                Icons.shield_outlined,
                color: colorScheme.onPrimaryContainer,
                size: 20,
              ),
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
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: DeveloperCredits.openInstagram,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      DeveloperCredits.attribution,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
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
                  ? 'Close search'
                  : 'Search sources',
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
