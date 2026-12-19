import 'package:material_ui/material_ui.dart';

/// Renders a source logo at uniform dimensions for assets, network URLs, or fallback.
class SourceLogo extends StatelessWidget {
  const SourceLogo({
    super.key,
    required this.logoUrl,
    required this.name,
    this.size = 56,
  });

  final String logoUrl;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final trimmed = logoUrl.trim();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: _buildImage(context, trimmed, colorScheme),
    );
  }

  Widget _buildImage(
    BuildContext context,
    String trimmed,
    ColorScheme colorScheme,
  ) {
    if (trimmed.isEmpty) {
      return _buildFallback(colorScheme);
    }

    if (trimmed.startsWith('assets/')) {
      return Image.asset(
        trimmed,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildFallback(colorScheme),
      );
    }

    final uri = Uri.tryParse(trimmed);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      return Image.network(
        trimmed,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildFallback(colorScheme),
      );
    }

    return _buildFallback(colorScheme);
  }

  Widget _buildFallback(ColorScheme colorScheme) {
    final initial = name.trim().isNotEmpty
        ? name.trim().substring(0, 1).toUpperCase()
        : 'M';
    return Center(
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.4,
          fontWeight: FontWeight.w700,
          color: colorScheme.primary,
        ),
      ),
    );
  }
}
