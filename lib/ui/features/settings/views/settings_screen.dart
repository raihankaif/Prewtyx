import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prewtyx/domain/models/app_settings.dart';
import 'package:prewtyx/domain/models/movie_source.dart';
import 'package:prewtyx/ui/core/constants/developer_credits.dart';
import 'package:prewtyx/ui/core/l10n/app_localizations.dart';
import 'package:prewtyx/ui/core/theme/app_theme.dart';
import 'package:prewtyx/ui/core/widgets/brand_icons.dart';
import 'package:prewtyx/ui/features/settings/view_models/settings_view_model.dart';

/// Application settings matching the UI/settings reference layout.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.viewModel,
    required this.currentSources,
    required this.onRestoreSources,
  });

  final SettingsViewModel viewModel;
  final List<MovieSource> currentSources;
  final Future<void> Function(List<MovieSource> sources) onRestoreSources;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([viewModel, viewModel.adShieldService]),
      builder: (context, _) {
        final settings = viewModel.settings;
        final colorScheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final blockedHosts = viewModel.adShieldService.recentBlockedHosts;
        final accentName = AppTheme.accentNameFor(settings.accentColorValue);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            _SectionHeader(title: l10n.appearanceAndLanguage),
            const SizedBox(height: 8),
            _SettingsContainer(
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                title: Text(
                  l10n.darkTheme,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  l10n.darkThemeDesc,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                value: settings.themeMode == ThemeMode.dark,
                onChanged: (isDark) => viewModel.setThemeMode(
                  isDark ? ThemeMode.dark : ThemeMode.light,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _SettingsContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.accentColor,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.accentColorDesc,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        l10n.accentName(accentName),
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: AppTheme.accentOptions.map((option) {
                      final selected =
                          option.color.toARGB32() == settings.accentColorValue;
                      final checkColor =
                          ThemeData.estimateBrightnessForColor(option.color) ==
                                  Brightness.light
                              ? Colors.black87
                              : Colors.white;
                      return Semantics(
                        label: l10n.accentName(option.name),
                        selected: selected,
                        button: true,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => viewModel.setAccentColor(option.color),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: option.color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected
                                    ? colorScheme.onSurface
                                    : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                            child: selected
                                ? Icon(
                                    Icons.check,
                                    size: 18,
                                    color: checkColor,
                                  )
                                : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _SettingsContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.languageTitle,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.languageDesc,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (var i = 0; i < AppLanguage.values.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        color:
                            colorScheme.outlineVariant.withValues(alpha: 0.5),
                      ),
                    InkWell(
                      onTap: () =>
                          viewModel.setLanguage(AppLanguage.values[i]),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppLanguage.values[i].label,
                              style: textTheme.bodyMedium,
                            ),
                            Icon(
                              AppLanguage.values[i] == settings.language
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              size: 20,
                              color: AppLanguage.values[i] == settings.language
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: l10n.webViewAndDomainGuard),
            const SizedBox(height: 8),
            _SettingsContainer(
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                title: Text(
                  l10n.showNavbarInWebView,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  l10n.showNavbarInWebViewDesc,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                value: settings.showNavbarInWebView,
                onChanged: viewModel.setShowNavbarInWebView,
              ),
            ),
            const SizedBox(height: 8),
            _SettingsContainer(
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                title: Text(
                  l10n.crossDomainPrompt,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  l10n.crossDomainPromptDesc,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                value: settings.crossDomainPrompt,
                onChanged: viewModel.setCrossDomainPrompt,
              ),
            ),
            const SizedBox(height: 8),
            _SettingsContainer(
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                title: Text(
                  l10n.adShield,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  l10n.adShieldDesc,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                value: settings.adShieldEnabled,
                onChanged: viewModel.setAdShieldEnabled,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.recentBlockedHosts,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (blockedHosts.isNotEmpty)
                        TextButton(
                          onPressed:
                              viewModel.adShieldService.clearRecentBlockedHosts,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          child: Text(l10n.clear),
                        ),
                      Text(
                        '${blockedHosts.length}',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (blockedHosts.isEmpty)
                    Text(
                      l10n.noBlockedHosts,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    ...blockedHosts.take(5).map(
                          (entry) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.host,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontFamily: 'monospace',
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  entry.sourceName,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: l10n.backupAndRestore),
            const SizedBox(height: 8),
            _SettingsContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.importExportSources,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.importExportDesc,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: () => _handleImport(context),
                          style: FilledButton.styleFrom(
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const Icon(Icons.upload, size: 18),
                          label: Text(l10n.importSources),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: () => _handleExport(context),
                          style: FilledButton.styleFrom(
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const Icon(Icons.download, size: 18),
                          label: Text(l10n.exportSources),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: colorScheme.outlineVariant),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DeveloperCredits.attribution,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '•',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.outlineVariant,
                          ),
                        ),
                      ),
                      Text(
                        DeveloperCredits.appVersion,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: DeveloperCredits.openGitHub,
                        style: OutlinedButton.styleFrom(
                          shape: const StadiumBorder(),
                          side: BorderSide(color: colorScheme.outlineVariant),
                          backgroundColor: colorScheme.surfaceContainer,
                        ),
                        icon: BrandIcons.github(
                          color: colorScheme.onSurface,
                          size: 16,
                        ),
                        label: const Text('GitHub'),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: DeveloperCredits.openInstagram,
                        style: OutlinedButton.styleFrom(
                          shape: const StadiumBorder(),
                          side: BorderSide(color: colorScheme.outlineVariant),
                          backgroundColor: colorScheme.surfaceContainer,
                        ),
                        icon: BrandIcons.instagram(
                          color: colorScheme.onSurface,
                          size: 16,
                        ),
                        label: const Text('Instagram'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleExport(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    try {
      final exported = await viewModel.exportSources(currentSources);
      if (!context.mounted) return;
      if (exported) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.sourcesExported)),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      final jsonText = viewModel.encodeBackupJson(currentSources);
      await Clipboard.setData(ClipboardData(text: jsonText));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.backupCopied),
        ),
      );
    }
  }

  Future<void> _handleImport(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    try {
      final imported = await viewModel.importSourcesFromFile();
      if (imported == null || !context.mounted) return;
      await onRestoreSources(imported);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.importedCount(imported.length)),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.importFailed),
        ),
      );
    }
  }
}

class _SettingsContainer extends StatelessWidget {
  const _SettingsContainer({
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: padding != null ? Padding(padding: padding!, child: child) : child,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
      ),
    );
  }
}
