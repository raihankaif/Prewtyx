import 'package:material_ui/material_ui.dart';
import 'package:prewtyx/domain/models/movie_source.dart';
import 'package:prewtyx/ui/core/widgets/source_logo.dart';

/// Add or Edit Source form with uniform 48x48 logo preview row.
class SourceEditorScreen extends StatefulWidget {
  const SourceEditorScreen({
    super.key,
    this.initialSource,
    required this.onSave,
    this.onCancel,
  });

  final MovieSource? initialSource;
  final Future<void> Function(MovieSource source) onSave;
  final VoidCallback? onCancel;

  @override
  State<SourceEditorScreen> createState() => _SourceEditorScreenState();
}

class _SourceEditorScreenState extends State<SourceEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _urlController;
  late final TextEditingController _logoUrlController;
  bool _isSaving = false;

  bool get _isEditing => widget.initialSource != null;

  @override
  void initState() {
    super.initState();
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
      _nameController.text = widget.initialSource?.name ?? '';
      _urlController.text = widget.initialSource?.url ?? '';
      _logoUrlController.text = widget.initialSource?.logoUrl ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _logoUrlController.dispose();
    super.dispose();
  }

  String _normalizeUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return trimmed;
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      return 'https://$trimmed';
    }
    return trimmed;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);

    try {
      final source = MovieSource(
        id: widget.initialSource?.id ??
            'src-${DateTime.now().microsecondsSinceEpoch}',
        name: _nameController.text.trim(),
        url: _normalizeUrl(_urlController.text),
        logoUrl: _logoUrlController.text.trim(),
      );
      await widget.onSave(source);
      if (!_isEditing && mounted) {
        _nameController.clear();
        _urlController.clear();
        _logoUrlController.clear();
        setState(() {});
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

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEditing ? 'Edit Movie Source' : 'Add Movie Source',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Save a movie site URL to your source list',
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
                        logoUrl: _logoUrlController.text,
                        name: _nameController.text,
                        size: 48,
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fixed 48x48 Logo Crop',
                          style: textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Auto-cropped square in Home list',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Source Name',
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'e.g. CineVault',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a source name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Movie Site URL',
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.link),
                hintText: 'https://movies.example',
              ),
              validator: (value) {
                final normalized = _normalizeUrl(value ?? '');
                final uri = Uri.tryParse(normalized);
                if (normalized.isEmpty ||
                    uri == null ||
                    uri.host.isEmpty ||
                    (uri.scheme != 'http' && uri.scheme != 'https')) {
                  return 'Enter a valid HTTP or HTTPS URL';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Logo URL',
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _logoUrlController,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.image_outlined),
                hintText: 'https://movies.example/logo.png',
              ),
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
                      child: const Text('Cancel'),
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
                    child: Text(_isEditing ? 'Save Changes' : 'Save Source'),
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
