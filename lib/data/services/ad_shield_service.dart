import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:prewtyx/domain/models/blocked_host_entry.dart';

/// uBlock Origin-inspired network and cosmetic ad/tracker blocking engine.
class AdShieldService extends ChangeNotifier {
  static const int _maxRecentHosts = 50;

  final List<BlockedHostEntry> _recentBlockedHosts = <BlockedHostEntry>[];

  List<BlockedHostEntry> get recentBlockedHosts =>
      List<BlockedHostEntry>.unmodifiable(_recentBlockedHosts);

  /// Baseline ad, tracker, pop-under, and malware domains (per ADS.md).
  static const Set<String> _blockedDomains = <String>{
    // Google Ad & Tag Ecosystem
    'doubleclick.net',
    'googlesyndication.com',
    'googleadservices.com',
    'googletagservices.com',
    'googletagmanager.com',
    'google-analytics.com',
    'adservice.google.com',
    'imasdk.googleapis.com',
    '2mdn.net',
    // Amazon / Meta / Microsoft / Yahoo
    'amazon-adsystem.com',
    'assoc-amazon.com',
    'aaxads.com',
    'facebook.net',
    'clarity.ms',
    'ads.yahoo.com',
    'advertising.com',
    // Programmatic Exchanges, SSPs, DSPs & Header Bidding
    'adnxs.com',
    'rubiconproject.com',
    'pubmatic.com',
    'openx.net',
    'criteo.com',
    'criteo.net',
    'adsrvr.org',
    'casalemedia.com',
    'indexww.com',
    'bidswitch.net',
    'smartadserver.com',
    'adform.net',
    'adroll.com',
    'sharethrough.com',
    'triplelift.com',
    'sovrn.com',
    '33across.com',
    'prebid.org',
    // Publisher & Video Ad Networks
    'mediavine.com',
    'adthrive.com',
    'raptive.com',
    'ezoic.net',
    'nitropay.com',
    'teads.tv',
    'spotxchange.com',
    'springserve.com',
    // Native / Content Recommendation
    'taboola.com',
    'outbrain.com',
    'mgid.com',
    'revcontent.com',
    'zergnet.com',
    // Pop-under & Aggressive Streaming Ad Networks
    'popads.net',
    'popcash.net',
    'propellerads.com',
    'exoclick.com',
    'exosrv.com',
    'juicyads.com',
    'trafficjunky.com',
    'onclickalgo.com',
    'acscdn.com',
    'adsterra.com',
    'highperformanceformat.com',
    'profitablecpmrate.com',
    'monetag.com',
    'hilltopads.net',
    'clickadu.com',
    'galaksion.com',
    'pushground.com',
    'richpush.co',
    'evadav.com',
    'ad-maven.com',
    'admaven.com',
    'alwingulla.com',
    'tsyndicate.com',
    'realsrv.com',
    'magsrv.com',
    // Mobile Ad SDKs
    'applovin.com',
    'unity3d.com',
    'vungle.com',
    'inmobi.com',
    'chartboost.com',
    'mopub.com',
    'adcolony.com',
    'fyber.com',
    'tapjoy.com',
    // Analytics, Telemetry & Session Replay
    'scorecardresearch.com',
    'quantserve.com',
    'chartbeat.com',
    'hotjar.com',
    'mixpanel.com',
    'segment.io',
    'amplitude.com',
    'sentry.io',
    'newrelic.com',
    'branch.rocks',
    'openapp.link',
  };

  static final List<RegExp> _blockedUrlPatterns = <RegExp>[
    RegExp(r'/(ads|adserver|adservice|popunder|popup_ad|prebid)/', caseSensitive: false),
    RegExp(r'(adsbygoogle|pagead|popads|vast\.xml|vmap\.xml)', caseSensitive: false),
  ];

  // Transparent 1x1 GIF bytes for image surrogates.
  static final Uint8List _transparentGifBytes = Uint8List.fromList(<int>[
    0x47, 0x49, 0x46, 0x38, 0x39, 0x61, 0x01, 0x00, 0x01, 0x00, 0x80, 0x00,
    0x00, 0xFF, 0xFF, 0xFF, 0x00, 0x00, 0x00, 0x21, 0xF9, 0x04, 0x01, 0x00,
    0x00, 0x00, 0x00, 0x2C, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00,
    0x00, 0x02, 0x02, 0x44, 0x01, 0x00, 0x3B,
  ]);

  /// Returns true if [uri] matches a blocked ad/tracker domain or URL pattern.
  bool shouldBlockRequest(Uri uri) {
    final host = uri.host.toLowerCase();
    if (host.isEmpty) {
      return false;
    }

    if (_matchesBlockedDomain(host)) {
      return true;
    }

    final fullUrl = uri.toString();
    for (final pattern in _blockedUrlPatterns) {
      if (pattern.hasMatch(fullUrl)) {
        return true;
      }
    }
    return false;
  }

  bool _matchesBlockedDomain(String host) {
    if (_blockedDomains.contains(host)) {
      return true;
    }
    var dotIndex = host.indexOf('.');
    while (dotIndex != -1) {
      final parent = host.substring(dotIndex + 1);
      if (_blockedDomains.contains(parent)) {
        return true;
      }
      dotIndex = host.indexOf('.', dotIndex + 1);
    }
    return false;
  }

  /// Records a blocked host for the Settings recent blocked hosts list.
  void recordBlockedHost(String host, String sourceName) {
    final normalized = host.toLowerCase().trim();
    if (normalized.isEmpty) return;

    _recentBlockedHosts.removeWhere(
      (entry) => entry.host == normalized && entry.sourceName == sourceName,
    );
    _recentBlockedHosts.insert(
      0,
      BlockedHostEntry(
        host: normalized,
        timestamp: DateTime.now(),
        sourceName: sourceName,
      ),
    );
    if (_recentBlockedHosts.length > _maxRecentHosts) {
      _recentBlockedHosts.removeRange(
        _maxRecentHosts,
        _recentBlockedHosts.length,
      );
    }
    notifyListeners();
  }

  void clearRecentBlockedHosts() {
    if (_recentBlockedHosts.isEmpty) return;
    _recentBlockedHosts.clear();
    notifyListeners();
  }

  /// Builds a lightweight surrogate response to prevent broken page scripts.
  WebResourceResponse buildSurrogateResponse(Uri uri) {
    final path = uri.path.toLowerCase();
    if (path.endsWith('.js')) {
      return WebResourceResponse(
        contentType: 'application/javascript',
        contentEncoding: 'utf-8',
        statusCode: 200,
        reasonPhrase: 'OK',
        data: Uint8List.fromList(utf8.encode('/* Ad-Shield surrogate */')),
      );
    }
    if (path.endsWith('.css')) {
      return WebResourceResponse(
        contentType: 'text/css',
        contentEncoding: 'utf-8',
        statusCode: 200,
        reasonPhrase: 'OK',
        data: Uint8List.fromList(utf8.encode('/* Ad-Shield surrogate */')),
      );
    }
    if (path.endsWith('.json')) {
      return WebResourceResponse(
        contentType: 'application/json',
        contentEncoding: 'utf-8',
        statusCode: 200,
        reasonPhrase: 'OK',
        data: Uint8List.fromList(utf8.encode('{}')),
      );
    }
    if (path.endsWith('.gif') ||
        path.endsWith('.png') ||
        path.endsWith('.jpg') ||
        path.endsWith('.jpeg') ||
        path.endsWith('.webp')) {
      return WebResourceResponse(
        contentType: 'image/gif',
        statusCode: 200,
        reasonPhrase: 'OK',
        data: _transparentGifBytes,
      );
    }
    return WebResourceResponse(
      contentType: 'text/plain',
      contentEncoding: 'utf-8',
      statusCode: 204,
      reasonPhrase: 'No Content',
      data: Uint8List(0),
    );
  }

  /// Scoped cosmetic CSS hiding and pop-under neutralization script.
  static const String cosmeticHidingScript = r'''
(function() {
  if (window.__prewtyxAdShieldInjected) return;
  window.__prewtyxAdShieldInjected = true;

  var css = [
    'ins.adsbygoogle',
    '[id^="div-gpt-ad"]',
    '[class*="ad-banner"]',
    '[class*="ad-container"]',
    '[class*="ad-wrapper"]',
    '[class*="pop-overlay"]',
    '[id*="taboola"]',
    '[id*="outbrain"]',
    '.mgbox',
    'iframe[src*="doubleclick.net"]',
    'iframe[src*="googlesyndication.com"]',
    'iframe[src*="popads.net"]',
    'iframe[src*="exoclick.com"]',
    'iframe[src*="adsterra.com"]',
    'iframe[src*="magsrv.com"]'
  ].join(',') + '{display:none!important;visibility:hidden!important;height:0!important;width:0!important;}';

  var style = document.createElement('style');
  style.id = 'prewtyx-adshield-style';
  style.textContent = css;
  (document.head || document.documentElement).appendChild(style);
})();
''';
}
