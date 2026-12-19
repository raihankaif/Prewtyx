import 'package:flutter_test/flutter_test.dart';
import 'package:prewtyx/data/services/ad_shield_service.dart';
import 'package:prewtyx/data/services/domain_guard_service.dart';
import 'package:prewtyx/data/services/source_backup_service.dart';
import 'package:prewtyx/domain/models/movie_source.dart';

void main() {
  group('DomainGuardService', () {
    final guard = DomainGuardService();

    test('allows same base domain and subdomains', () {
      final decision = guard.evaluateNavigation(
        targetUri: Uri.parse('https://cdn.cineby.app/stream/123'),
        sourceUrl: 'https://www.cineby.app',
        sessionAllowedHosts: const <String>{},
      );
      expect(decision, NavigationDecision.allow);
    });

    test('detects cross-domain navigation', () {
      final decision = guard.evaluateNavigation(
        targetUri: Uri.parse('https://other-site.com/redirect'),
        sourceUrl: 'https://www.cineby.app',
        sessionAllowedHosts: const <String>{},
      );
      expect(decision, NavigationDecision.crossDomain);
    });

    test('allows host when present in sessionAllowedHosts', () {
      final decision = guard.evaluateNavigation(
        targetUri: Uri.parse('https://player.partner.net/embed'),
        sourceUrl: 'https://www.cineby.app',
        sessionAllowedHosts: const <String>{'player.partner.net'},
      );
      expect(decision, NavigationDecision.allow);
    });

    test('blocks external non-http schemes', () {
      for (final raw in [
        'intent://scan/#Intent;scheme=zxing;end',
        'market://details?id=com.example',
        'mailto:test@example.com',
        'tel:+1234567890',
      ]) {
        final decision = guard.evaluateNavigation(
          targetUri: Uri.parse(raw),
          sourceUrl: 'https://www.cineby.app',
          sessionAllowedHosts: const <String>{},
        );
        expect(decision, NavigationDecision.blockExternalScheme);
      }
    });
  });

  group('AdShieldService', () {
    test('blocks known ad networks and trackers', () {
      final shield = AdShieldService();
      expect(
        shield.shouldBlockRequest(
          Uri.parse('https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js'),
        ),
        isTrue,
      );
      expect(
        shield.shouldBlockRequest(Uri.parse('https://cdn.popads.net/pop.js')),
        isTrue,
      );
      expect(
        shield.shouldBlockRequest(Uri.parse('https://www.cineby.app/movies')),
        isFalse,
      );
    });

    test('records and clears recent blocked hosts', () {
      final shield = AdShieldService();
      shield.recordBlockedHost('doubleclick.net', 'Cineby');
      expect(shield.recentBlockedHosts.length, 1);
      expect(shield.recentBlockedHosts.first.host, 'doubleclick.net');
      shield.clearRecentBlockedHosts();
      expect(shield.recentBlockedHosts, isEmpty);
    });

    test('builds appropriate surrogate responses', () {
      final shield = AdShieldService();
      final jsResp = shield.buildSurrogateResponse(
        Uri.parse('https://doubleclick.net/ad.js'),
      );
      expect(jsResp.contentType, 'application/javascript');
      expect(jsResp.statusCode, 200);

      final imgResp = shield.buildSurrogateResponse(
        Uri.parse('https://doubleclick.net/pixel.gif'),
      );
      expect(imgResp.contentType, 'image/gif');
      expect(imgResp.statusCode, 200);
    });
  });

  group('SourceBackupService', () {
    test('encodes and decodes sources cleanly', () {
      final backup = SourceBackupService();
      const sources = <MovieSource>[
        MovieSource(
          id: '1',
          name: 'Test Source',
          url: 'https://example.com',
          logoUrl: 'https://example.com/logo.png',
        ),
      ];
      final encoded = backup.encodeSources(sources);
      final decoded = backup.decodeSources(encoded);
      expect(decoded, equals(sources));
    });
  });
}
