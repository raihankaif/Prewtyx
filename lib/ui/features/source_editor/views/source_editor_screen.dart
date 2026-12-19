import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:prewtyx/data/services/favicon_service.dart';
import 'package:prewtyx/domain/models/movie_source.dart';
import 'package:prewtyx/ui/core/l10n/app_localizations.dart';
import 'package:prewtyx/ui/core/widgets/source_logo.dart';

/// Add or Edit Source form with automatic favicon fetching and optional Logo URL override.
class SourceEditorScreen extends StatefulWidget {
  const SourceEditorScreen({
    super.key,
    this.initialSource,
    required this.onSave,
    this.onCancel,
    this.faviconService,
  });

  final MovieSource? initialSource;
  final Future<void> Function(MovieSource source) onSave;
  final VoidCallback? onCancel;
  final FaviconService? faviconService;

  @override
  State<SourceEditorScreen> createState() => _SourceEditorScreenState();
}

class _SourceEditorScreenState extends State<SourceEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final FaviconService _faviconService;
  late final TextEditingController _nameController;
  late final TextEditingController _urlController;
  late final TextEditingController _logoUrlController;
  Timer? _faviconDebounce;
  String? _autoFaviconUrl;
  bool _isFetchingFavicon = false;
  bool _isSaving = false;

  bool get _isEditing => widget.initialSource != null;

  @override
  void initState() {
    super.initState();
    _faviconService = widget.faviconService ?? FaviconService();
    _nameController = TextEditingController(
      text: widget.initialSource?.name ?? '',
    );
    _urlController = TextEditingController(
      text: widget.initialSource?.url ?? '',
    );
    _logoUrlController = TextEditingController(
      text: widget.initialSource?.logoUrl ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant SourceEditorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSource?.id != widget.initialSource?.id) {
      _faviconDebounce?.cancel();
      _nameController.text = widget.initialSource?.name ?? '';
      _urlController.text = widget.initialSource?.url ?? '';
      _logoUrlController.text = widget.initialSource?.logoUrl ?? '';
      _autoFaviconUrl = null;
      _isFetchingFavicon = false;
    }
  }

  @override
  void dispose() {
    _faviconDebounce?.cancel();
    _nameController.dispose();
    _urlController.dispose();
    _logoUrlController.dispose();
    super.dispose();
  }

  void _onUrlChanged(String rawValue) {
    _faviconDebounce?.cancel();

    final trimmed = rawValue.trim();
    if (trimmed.isEmpty) {
      if (_autoFaviconUrl != null || _isFetchingFavicon) {
        setState(() {
          _autoFaviconUrl = null;
          _isFetchingFavicon = false;
        });
      }
      return;
    }

    final normalized = _faviconService.normalizeSiteUrl(trimmed);
    final uri = Uri.tryParse(normalized);
    if (uri == null || !uri.host.contains('.')) {
      return;
    }

    _faviconDebounce = Timer(const Duration(milliseconds: 450), () {
      _resolveFavicon(normalized);
    });
  }

  Future<void> _resolveFavicon(String siteUrl) async {
    if (!mounted) return;
    setState(() => _isFetchingFavicon = true);

    final fetched = await _faviconService.fetchFaviconUrl(siteUrl);
    if (!mounted) return;

    // Ignore stale response if user changed the URL while fetching.
    final currentNormalized =
        _faviconService.normalizeSiteUrl(_urlController.text);
    if (currentNormalized != siteUrl) {
      return;
    }

    setState(() {
      _autoFaviconUrl = fetched;
      _isFetchingFavicon = false;
    });
  }

  String _effectiveLogoUrl() {
    final customLogo = _logoUrlController.text.trim();
    if (customLogo.isNotEmpty) {
      return customLogo;
    }
    if (_autoFaviconUrl != null && _autoFaviconUrl!.isNotEmpty) {
      return _autoFaviconUrl!;
    }
    final normalizedSite =
        _faviconService.normalizeSiteUrl(_urlController.text);
    final uri = Uri.tryParse(normalizedSite);
    if (uri != null) {
      return _faviconService.buildDefaultFaviconUrl(uri) ?? '';
    }
    return '';
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);

    try {
      final normalizedUrl =
          _faviconService.normalizeSiteUrl(_urlController.text);
      var resolvedLogo = _logoUrlController.text.trim();
      if (resolvedLogo.isEmpty) {
        resolvedLogo = _autoFaviconUrl ??
            (await _faviconService.fetchFaviconUrl(normalizedUrl)) ??
            '';
      }

      final source = MovieSource(
        id: widget.initialSource?.id ??
            'src-${DateTime.now().microsecondsSinceEpoch}',
        name: _nameController.text.trim(),
        url: normalizedUrl,
        logoUrl: resolvedLogo,
      );
      await widget.onSave(source);
      if (!_isEditing && mounted) {
        _nameController.clear();
        _urlController.clear();
        _logoUrlController.clear();
        setState(() {
          _autoFaviconUrl = null;
          _isFetchingFavicon = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEditing ? l10n.editMovieSource : l10n.addMovieSource,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.saveMovieSiteSubtitle,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  ListenableBuilder(
                    listenable: Listenable.merge([
                      _nameController,
                      _logoUrlController,
                    ]),
                    builder: (context, _) {
                      return SourceLogo(
                        logoUrl: _effectiveLogoUrl(),
                        name: _nameController.text,
                        size: 48,
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ListenableBuilder(
                      listenable: _logoUrlController,
                      builder: (context, _) {
                        final hasCustomLogo =
                            _logoUrlController.text.trim().isNotEmpty;
                        final statusText = hasCustomLogo
                            ? l10n.usingCustomLogoUrl
                            : _isFetchingFavicon
                                ? l10n.fetchingFavicon
                                : _autoFaviconUrl != null
                                    ? l10n.faviconAutoFetched
                                    : l10n.autoCroppedSquare;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.fixedLogoCrop,
                              style: textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              statusText,
                              style: textTheme.bodySmall?.copyWith(
                                color: (!hasCustomLogo && _isFetchingFavicon)
                                    ? colorScheme.primary
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.sourceNameLabel,
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: l10n.sourceNameHint,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.sourceNameRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              l10n.movieSiteUrlLabel,
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.next,
              onChanged: _onUrlChanged,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.link),
                hintText: 'https://movies.example',
              ),
              validator: (value) {
                final normalized =
                    _faviconService.normalizeSiteUrl(value ?? '');
                final uri = Uri.tryParse(normalized);
                if (normalized.isEmpty ||
                    uri == null ||
                    uri.host.isEmpty ||
                    (uri.scheme != 'http' && uri.scheme != 'https')) {
                  return l10n.invalidUrlError;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              l10n.logoUrlOptionalLabel,
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            ListenableBuilder(
              listenable: _logoUrlController,
              builder: (context, _) {
                return TextFormField(
                  controller: _logoUrlController,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.image_outlined),
                    hintText: l10n.logoUrlHint,
                    suffixIcon: _logoUrlController.text.trim().isNotEmpty
                        ? IconButton(
                            tooltip: l10n.clearLogoUrlTooltip,
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _logoUrlController.clear();
                            },
                          )
                        : null,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (widget.onCancel != null) ...[
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: _isSaving ? null : widget.onCancel,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: _isSaving ? null : _submit,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      _isEditing ? l10n.saveChanges : l10n.saveSource,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
