/// Decision returned by [DomainGuardService] for a navigation target.
enum NavigationDecision {
  allow,
  crossDomain,
  blockExternalScheme,
}

/// Enforces URL scheme lockdown and cross-domain navigation rules.
class DomainGuardService {
  static const Set<String> _multiPartTlds = <String>{
    'co.uk',
    'org.uk',
    'ac.uk',
    'co.jp',
    'ne.jp',
    'com.au',
    'net.au',
    'com.bd',
    'co.in',
    'com.br',
    'com.mx',
    'com.tr',
  };

  /// Only HTTP and HTTPS navigations are permitted inside the WebView.
  bool isAllowedScheme(Uri uri) {
    final scheme = uri.scheme.toLowerCase();
    return scheme == 'http' || scheme == 'https';
  }

  /// Extracts a normalized base domain (eTLD+1) from a hostname.
  String extractBaseDomain(String host) {
    final normalized = host.toLowerCase().trim();
    if (normalized.isEmpty) return '';

    final parts = normalized.split('.');
    if (parts.length <= 2) {
      return normalized;
    }

    final lastTwo = '${parts[parts.length - 2]}.${parts[parts.length - 1]}';
    if (_multiPartTlds.contains(lastTwo) && parts.length >= 3) {
      return '${parts[parts.length - 3]}.$lastTwo';
    }
    return lastTwo;
  }

  /// Evaluates whether [targetUri] stays within [sourceUrl]'s domain or
  /// is explicitly allowed in [sessionAllowedHosts].
  NavigationDecision evaluateNavigation({
    required Uri targetUri,
    required String sourceUrl,
    required Set<String> sessionAllowedHosts,
  }) {
    if (!isAllowedScheme(targetUri)) {
      return NavigationDecision.blockExternalScheme;
    }

    final targetHost = targetUri.host.toLowerCase();
    if (targetHost.isEmpty) {
      return NavigationDecision.blockExternalScheme;
    }

    if (sessionAllowedHosts.contains(targetHost)) {
      return NavigationDecision.allow;
    }

    final sourceUri = Uri.tryParse(sourceUrl);
    if (sourceUri == null || sourceUri.host.isEmpty) {
      return NavigationDecision.crossDomain;
    }

    final sourceBase = extractBaseDomain(sourceUri.host);
    final targetBase = extractBaseDomain(targetHost);
    if (sourceBase == targetBase) {
      return NavigationDecision.allow;
    }

    return NavigationDecision.crossDomain;
  }
}
