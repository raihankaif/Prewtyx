import 'package:flutter_test/flutter_test.dart';
import 'package:prewtyx/data/repositories/last_seen_repository.dart';
import 'package:prewtyx/data/repositories/source_repository.dart';
import 'package:prewtyx/data/services/ad_shield_service.dart';
import 'package:prewtyx/data/services/domain_guard_service.dart';
import 'package:prewtyx/data/services/favicon_service.dart';
import 'package:prewtyx/data/services/local_storage_service.dart';
import 'package:prewtyx/data/services/source_backup_service.dart';
import 'package:prewtyx/domain/models/last_seen_bookmark.dart';
import 'package:prewtyx/domain/models/movie_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  group('FaviconService', () {
    final service = FaviconService();

    test('extracts standard icon link from HTML and resolves relative path', () {
      const html = '''
        <html>
          <head>
            <link rel="icon" type="image/png" href="/assets/site-icon.png">
          </head>
        </html>
      ''';
      final icon = service.extractIconUrlFromHtml(
        html,
        Uri.parse('https://movies.example.com/watch/1'),
      );
      expect(icon, 'https://movies.example.com/assets/site-icon.png');
    });

    test('builds default /favicon.ico URL', () {
      final icon = service.buildDefaultFaviconUrl(
        Uri.parse('https://movies.example.com/home'),
      );
      expect(icon, 'https://movies.example.com/favicon.ico');
    });
  });

  group('LastSeenBookmark', () {
    test('serializes and deserializes cleanly', () {
      final bookmark = LastSeenBookmark(
        sourceId: 'default-cineby',
        sourceName: 'Cineby',
        url: 'https://www.cineby.app/movie/42',
        label: 'S01E04 • 18:20',
        updatedAt: DateTime.utc(2026, 12, 19, 12, 0),
      );
      final restored = LastSeenBookmark.fromJson(bookmark.toJson());
      expect(restored, equals(bookmark));
    });
  });

  group('SourceRepository', () {
    test('preloads all 9 link.txt sources in exact serial order', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final repo = SourceRepository(LocalStorageService());
      final sources = await repo.getSources();
      expect(
        sources.map((s) => s.url).toList(),
        equals(const <String>[
          'https://movieboxhd.net/',
          'https://movielinkbd.tv/',
          'https://new18.hdhub4u.cl/',
          'https://www.shemaroome.com/',
          'https://flixhub.net/',
          'https://moviehaat.net/',
          'http://moviemazic.xyz/',
          'https://www.ftpbd.net/',
          'https://www.viki.com/',
        ]),
      );
    });
  });

  group('LastSeenRepository', () {
    test('persists multiple items without overwriting and deduplicates by URL', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final repo = LastSeenRepository(LocalStorageService());

      await repo.saveBookmark(
        LastSeenBookmark(
          sourceId: 'default-movieboxhd',
          sourceName: 'MovieBoxHD',
          url: 'https://movieboxhd.net/watch/1',
          label: 'S01E01',
          updatedAt: DateTime.utc(2026, 12, 19, 10, 0),
        ),
      );
      await repo.saveBookmark(
        LastSeenBookmark(
          sourceId: 'default-viki',
          sourceName: 'Viki',
          url: 'https://www.viki.com/watch/2',
          label: 'E05 • 12:10',
          updatedAt: DateTime.utc(2026, 12, 19, 11, 0),
        ),
      );
      final updated = await repo.saveBookmark(
        LastSeenBookmark(
          sourceId: 'default-movieboxhd',
          sourceName: 'MovieBoxHD',
          url: 'https://movieboxhd.net/watch/1/',
          label: 'S01E01 • 24:00',
          updatedAt: DateTime.utc(2026, 12, 19, 12, 0),
        ),
      );

      expect(updated.length, 2);
      expect(updated.first.label, 'S01E01 • 24:00');
      expect(updated.last.sourceName, 'Viki');
    });
  });
}
