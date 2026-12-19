import 'package:material_ui/material_ui.dart';
import 'package:prewtyx/domain/models/last_seen_bookmark.dart';
import 'package:prewtyx/domain/models/movie_source.dart';
import 'package:prewtyx/ui/core/l10n/app_localizations.dart';
import 'package:prewtyx/ui/core/widgets/source_logo.dart';
import 'package:prewtyx/ui/features/home/view_models/home_view_model.dart';

enum _CardAction { edit, delete }

/// Unified 2-column Material 3 source grid with collapsible search.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
    required this.onOpenSource,
    required this.onEditSource,
    this.onResumeLastSeen,
  });

  final HomeViewModel viewModel;
  final ValueChanged<MovieSource> onOpenSource;
  final ValueChanged<MovieSource> onEditSource;
  final ValueChanged<LastSeenBookmark>? onResumeLastSeen;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final sources = widget.viewModel.filteredSources;

        if (!widget.viewModel.isSearchExpanded &&
            _searchController.text.isNotEmpty) {
          _searchController.clear();
        }

        return Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 180,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        colorScheme.primary.withValues(alpha: 0.14),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: widget.viewModel.isSearchExpanded
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            onChanged: widget.viewModel.setSearchQuery,
                            decoration: InputDecoration(
                              hintText: l10n.filterSavedSourcesHint,
                              prefixIcon: const Icon(Icons.search),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(9999),
                                borderSide: BorderSide(
                                  color: colorScheme.outlineVariant,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(9999),
                                borderSide: BorderSide(
                                  color: colorScheme.outlineVariant,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(9999),
                                borderSide: BorderSide(
                                  color: colorScheme.primary,
                                  width: 1.5,
                                ),
                              ),
                              suffixIcon: IconButton(
                                tooltip: l10n.clearSearchTooltip,
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  _searchController.clear();
                                  widget.viewModel.setSearchQuery('');
                                  widget.viewModel.toggleSearch();
                                },
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                if (widget.viewModel.lastSeen != null &&
                    !widget.viewModel.isSearchExpanded)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: _LastSeenCard(
                      bookmark: widget.viewModel.lastSeen!,
                      onResume: () => widget.onResumeLastSeen
                          ?.call(widget.viewModel.lastSeen!),
                      onClear: widget.viewModel.clearLastSeen,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Text(
                    l10n.movieSources,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: sources.isEmpty
                      ? _EmptySourcesState(
                          isSearching: widget.viewModel.searchQuery.isNotEmpty,
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.15,
                          ),
                          itemCount: sources.length,
                          itemBuilder: (context, index) {
                            final source = sources[index];
                            return _SourceGridCard(
                              key: ValueKey<String>(source.id),
                              source: source,
                              onTap: () => widget.onOpenSource(source),
                              onEdit: () => widget.onEditSource(source),
                              onDelete: () => _confirmDelete(context, source),
                            );
                          },
                        ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, MovieSource source) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteSourceTitle),
        content: Text(l10n.deleteSourceMessage(source.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.viewModel.deleteSource(source.id);
    }
  }
}

class _SourceGridCard extends StatelessWidget {
  const _SourceGridCard({
    super.key,
    required this.source,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final MovieSource source;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorScheme.surfaceContainerHigh,
            colorScheme.surfaceContainer,
          ],
        ),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.8),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SourceLogo(
                      logoUrl: source.logoUrl,
                      name: source.name,
                      size: 48,
                    ),
                    SizedBox(
                      width: 32,
                      height: 32,
                      child: PopupMenuButton<_CardAction>(
                        padding: EdgeInsets.zero,
                        tooltip: l10n.sourceOptionsTooltip,
                        icon: Icon(
                          Icons.more_vert,
                          size: 20,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        onSelected: (action) {
                          switch (action) {
                            case _CardAction.edit:
                              onEdit();
                            case _CardAction.delete:
                              onDelete();
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem<_CardAction>(
                            value: _CardAction.edit,
                            child: Row(
                              children: [
                                const Icon(Icons.edit_outlined, size: 18),
                                const SizedBox(width: 10),
                                Text(l10n.edit),
                              ],
                            ),
                          ),
                          PopupMenuItem<_CardAction>(
                            value: _CardAction.delete,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                  color: colorScheme.tertiary,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  l10n.delete,
                                  style: TextStyle(color: colorScheme.tertiary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Text(
                  source.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LastSeenCard extends StatelessWidget {
  const _LastSeenCard({
    required this.bookmark,
    required this.onResume,
    required this.onClear,
  });

  final LastSeenBookmark bookmark;
  final VoidCallback onResume;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Material(
      color: colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colorScheme.primary.withValues(alpha: 0.45),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onResume,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.bookmark_added_outlined,
                  color: colorScheme.onPrimaryContainer,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.lastSeen,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      bookmark.label.isNotEmpty
                          ? '${bookmark.sourceName} • ${bookmark.label}'
                          : bookmark.sourceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                onPressed: onResume,
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: const StadiumBorder(),
                ),
                child: Text(l10n.resume),
              ),
              IconButton(
                tooltip: l10n.clearProgressTooltip,
                icon: Icon(
                  Icons.close,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                onPressed: onClear,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptySourcesState extends StatelessWidget {
  const _EmptySourcesState({required this.isSearching});

  final bool isSearching;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSearching ? Icons.search_off : Icons.movie_filter_outlined,
              size: 48,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              isSearching ? l10n.noMatchingSources : l10n.noSavedSources,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              isSearching ? l10n.tryDifferentSearch : l10n.useAddTabHint,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
