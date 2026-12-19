import 'dart:convert';
import 'dart:io';

/// Resolves and fetches a website's favicon URL with /favicon.ico fallback.
class FaviconService {
  static const Duration _timeout = Duration(seconds: 4);

  static final RegExp _linkTagRegex = RegExp(
    r'<link\b[^>]*>',
    caseSensitive: false,
  );
  static final RegExp _relAttrRegex = RegExp(
    r'''rel\s*=\s*["']([^"']+)["']''',
    caseSensitive: false,
  );
  static final RegExp _hrefAttrRegex = RegExp(
    r'''href\s*=\s*["']([^"']+)["']''',
    caseSensitive: false,
  );

  /// Normalizes a raw user-entered URL by defaulting to HTTPS when missing.
  String normalizeSiteUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return trimmed;
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      return 'https://$trimmed';
    }
    return trimmed;
  }

  /// Returns the canonical `/favicon.ico` URL for [siteUri], or null if invalid.
  String? buildDefaultFaviconUrl(Uri siteUri) {
    if (siteUri.host.isEmpty ||
        (siteUri.scheme != 'http' && siteUri.scheme != 'https')) {
      return null;
    }
    return siteUri.replace(path: '/favicon.ico', query: null, fragment: null).toString();
  }

  /// Parses `<link rel="icon">` / `shortcut icon` / `apple-touch-icon` from HTML.
  String? extractIconUrlFromHtml(String html, Uri baseUri) {
    String? fallbackIcon;
    for (final match in _linkTagRegex.allMatches(html)) {
      final tag = match.group(0) ?? '';
      final relMatch = _relAttrRegex.firstMatch(tag);
      final hrefMatch = _hrefAttrRegex.firstMatch(tag);
      if (relMatch == null || hrefMatch == null) continue;

      final rel = (relMatch.group(1) ?? '').toLowerCase();
      final href = (hrefMatch.group(1) ?? '').trim();
      if (href.isEmpty) continue;

      final tokens = rel.split(RegExp(r'\s+'));
      final isStandardIcon = tokens.contains('icon') ||
          (tokens.contains('shortcut') && tokens.contains('icon'));
      final isAppleTouch = tokens.contains('apple-touch-icon') ||
          tokens.contains('apple-touch-icon-precomposed');

      if (!isStandardIcon && !isAppleTouch) continue;

      final resolved = baseUri.resolve(href);
      if (resolved.scheme != 'http' && resolved.scheme != 'https') continue;

      if (isStandardIcon) {
        return resolved.toString();
      }
      fallbackIcon ??= resolved.toString();
    }
    return fallbackIcon;
  }

  /// Attempts to fetch the site HTML to discover its icon, falling back to
  /// `<origin>/favicon.ico`. Returns null if [rawSiteUrl] is not a valid URL.
  Future<String?> fetchFaviconUrl(String rawSiteUrl) async {
    final normalized = normalizeSiteUrl(rawSiteUrl);
    final uri = Uri.tryParse(normalized);
    if (uri == null) return null;

    final defaultFavicon = buildDefaultFaviconUrl(uri);
    if (defaultFavicon == null) return null;

    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final request = await client.getUrl(uri).timeout(_timeout);
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36',
      );
      final response = await request.close().timeout(_timeout);
      if (response.statusCode >= 200 && response.statusCode < 400) {
        final contentType = response.headers.contentType?.mimeType ?? '';
        if (contentType.contains('html') || contentType.isEmpty) {
          final bytes = await response
              .fold<List<int>>(<int>[], (acc, chunk) {
                if (acc.length < 65536) {
                  acc.addAll(chunk);
                }
                return acc;
              })
              .timeout(_timeout);
          final html = utf8.decode(bytes, allowMalformed: true);
          final discovered = extractIconUrlFromHtml(html, uri);
          if (discovered != null && discovered.isNotEmpty) {
            return discovered;
          }
        }
      }
    } catch (_) {
      // Fall back to /favicon.ico when offline or blocked.
    } finally {
      client.close(force: true);
    }

    return defaultFavicon;
  }
}
