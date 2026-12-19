import 'dart:collection';

import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prewtyx/data/services/ad_shield_service.dart';
import 'package:prewtyx/data/services/domain_guard_service.dart';
import 'package:prewtyx/domain/models/app_settings.dart';
import 'package:prewtyx/domain/models/last_seen_bookmark.dart';
import 'package:prewtyx/domain/models/movie_source.dart';
import 'package:prewtyx/ui/core/l10n/app_localizations.dart';

/// Locked-down Movie WebView screen with Domain Guard, Ad-Shield, and
/// step-by-step history back navigation.
class WebViewScreen extends StatefulWidget {
  const WebViewScreen({
    super.key,
    required this.source,
    this.initialUrl,
    required this.settings,
    required this.adShieldService,
    required this.domainGuardService,
    this.onSaveLastSeen,
    required this.onSelectTab,
  });

  final MovieSource source;
  final String? initialUrl;
  final AppSettings settings;
  final AdShieldService adShieldService;
  final DomainGuardService domainGuardService;
  final Future<void> Function(LastSeenBookmark bookmark)? onSaveLastSeen;
  final ValueChanged<int> onSelectTab;

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  InAppWebViewController? _controller;
  final Set<String> _sessionAllowedHosts = <String>{};
  double _progress = 0;
  bool _isFullscreen = false;
  late bool _showBottomNavbar;
  bool _isPromptOpen = false;

  @override
  void initState() {
    super.initState();
    _showBottomNavbar = widget.settings.showNavbarInWebView;
  }

  @override
  void dispose() {
    if (_isFullscreen) {
      _restoreNormalOrientation();
    }
    super.dispose();
  }

  Future<void> _enterLandscapeFullscreen() async {
    await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  Future<void> _restoreNormalOrientation() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[]);
  }

  @override
  void didUpdateWidget(covariant WebViewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings.showNavbarInWebView !=
        widget.settings.showNavbarInWebView) {
      _showBottomNavbar = widget.settings.showNavbarInWebView;
    }
  }

  Future<void> _promptSaveLastSeen() async {
    final l10n = AppLocalizations.of(context);
    final currentWebUri = await _controller?.getUrl();
    final currentUrl = currentWebUri?.toString() ??
        widget.initialUrl ??
        widget.source.url;
    if (!mounted) return;

    final labelController = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.saveProgressTitle),
        content: TextField(
          controller: labelController,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: l10n.progressLabelField,
            hintText: l10n.progressLabelHint,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    final label = labelController.text.trim();
    labelController.dispose();

    if (saved == true && widget.onSaveLastSeen != null) {
      await widget.onSaveLastSeen!(
        LastSeenBookmark(
          sourceId: widget.source.id,
          sourceName: widget.source.name,
          url: currentUrl,
          label: label,
          updatedAt: DateTime.now(),
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.progressSaved)),
        );
      }
    }
  }

  Future<void> _handleBackNavigation() async {
    final controller = _controller;
    if (controller != null && await controller.canGoBack()) {
      await controller.goBack();
      return;
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<bool> _handleCrossDomain(Uri targetUri) async {
    final host = targetUri.host.toLowerCase();

    if (widget.settings.adShieldEnabled &&
        widget.adShieldService.shouldBlockRequest(targetUri)) {
      widget.adShieldService.recordBlockedHost(host, widget.source.name);
      return false;
    }

    if (!widget.settings.crossDomainPrompt) {
      return false;
    }

    if (_isPromptOpen || !mounted) {
      return false;
    }

    final sourceHost =
        Uri.tryParse(widget.source.url)?.host.toLowerCase() ?? widget.source.url;

    _isPromptOpen = true;
    try {
      final allowOnce = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _CrossDomainGuardDialog(
          sourceHost: sourceHost,
          targetHost: host,
        ),
      );
      if (allowOnce == true) {
        _sessionAllowedHosts.add(host);
        return true;
      }
      return false;
    } finally {
      _isPromptOpen = false;
    }
  }

  Future<NavigationActionPolicy> _evaluateUrlLoading(Uri? targetUri) async {
    if (targetUri == null) {
      return NavigationActionPolicy.CANCEL;
    }

    final decision = widget.domainGuardService.evaluateNavigation(
      targetUri: targetUri,
      sourceUrl: widget.source.url,
      sessionAllowedHosts: _sessionAllowedHosts,
    );

    switch (decision) {
      case NavigationDecision.blockExternalScheme:
        return NavigationActionPolicy.CANCEL;
      case NavigationDecision.allow:
        if (widget.settings.adShieldEnabled &&
            widget.adShieldService.shouldBlockRequest(targetUri)) {
          widget.adShieldService.recordBlockedHost(
            targetUri.host,
            widget.source.name,
          );
          return NavigationActionPolicy.CANCEL;
        }
        return NavigationActionPolicy.ALLOW;
      case NavigationDecision.crossDomain:
        final allowed = await _handleCrossDomain(targetUri);
        return allowed
            ? NavigationActionPolicy.ALLOW
            : NavigationActionPolicy.CANCEL;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBackNavigation();
        }
      },
      child: Scaffold(
        appBar: _isFullscreen
            ? null
            : AppBar(
                backgroundColor: colorScheme.surfaceContainerLow,
                leading: IconButton(
                  tooltip: l10n.backTooltip,
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _handleBackNavigation,
                ),
                title: Text(
                  widget.source.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                actions: [
                  if (widget.onSaveLastSeen != null)
                    IconButton(
                      tooltip: l10n.saveProgressTooltip,
                      icon: const Icon(Icons.bookmark_add_outlined),
                      onPressed: _promptSaveLastSeen,
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: IconButton.filledTonal(
                      tooltip: _showBottomNavbar
                          ? l10n.hideNavbarTooltip
                          : l10n.showNavbarTooltip,
                      icon: Icon(
                        _showBottomNavbar
                            ? Icons.web_asset
                            : Icons.web_asset_off,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _showBottomNavbar = !_showBottomNavbar;
                        });
                      },
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.reloadTooltip,
                    icon: const Icon(Icons.refresh),
                    onPressed: () => _controller?.reload(),
                  ),
                  IconButton(
                    tooltip: l10n.closeTooltip,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: Size.fromHeight(
                    _progress > 0 && _progress < 1 ? 3 : 1,
                  ),
                  child: _progress > 0 && _progress < 1
                      ? LinearProgressIndicator(
                          value: _progress,
                          minHeight: 3,
                        )
                      : Divider(
                          height: 1,
                          color: colorScheme.outlineVariant,
                        ),
                ),
              ),
        body: SafeArea(
          top: false,
          bottom: !_isFullscreen,
          child: InAppWebView(
            initialUrlRequest: URLRequest(
              url: WebUri(widget.initialUrl ?? widget.source.url),
            ),
            initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true,
              domStorageEnabled: true,
              databaseEnabled: true,
              cacheEnabled: true,
              cacheMode: CacheMode.LOAD_DEFAULT,
              useHybridComposition: true,
              mediaPlaybackRequiresUserGesture: false,
              allowsInlineMediaPlayback: true,
              supportMultipleWindows: true,
              javaScriptCanOpenWindowsAutomatically: false,
              useShouldOverrideUrlLoading: true,
              useShouldInterceptRequest: true,
              useOnDownloadStart: true,
              allowFileAccess: false,
              allowContentAccess: false,
              supportZoom: true,
              builtInZoomControls: true,
              displayZoomControls: false,
              transparentBackground: false,
              verticalScrollBarEnabled: true,
              horizontalScrollBarEnabled: false,
            ),
            initialUserScripts: UnmodifiableListView<UserScript>([
              if (widget.settings.adShieldEnabled)
                UserScript(
                  source: AdShieldService.cosmeticHidingScript,
                  injectionTime: UserScriptInjectionTime.AT_DOCUMENT_END,
                ),
            ]),
            onWebViewCreated: (controller) {
              _controller = controller;
            },
            onProgressChanged: (controller, progress) {
              if (!mounted) return;
              setState(() {
                _progress = progress / 100.0;
              });
            },
            onLoadStop: (controller, url) async {
              if (widget.settings.adShieldEnabled) {
                await controller.evaluateJavascript(
                  source: AdShieldService.cosmeticHidingScript,
                );
              }
            },
            onEnterFullscreen: (controller) async {
              await _enterLandscapeFullscreen();
              if (!mounted) return;
              setState(() {
                _isFullscreen = true;
              });
            },
            onExitFullscreen: (controller) async {
              await _restoreNormalOrientation();
              if (!mounted) return;
              setState(() {
                _isFullscreen = false;
              });
            },
            // Downloads are strictly disabled in V1.
            onDownloadStartRequest: (controller, request) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.downloadsDisabled),
                ),
              );
            },
            shouldOverrideUrlLoading: (controller, navigationAction) async {
              final targetUri = navigationAction.request.url?.uriValue;
              return _evaluateUrlLoading(targetUri);
            },
            onCreateWindow: (controller, createWindowAction) async {
              final targetUri = createWindowAction.request.url?.uriValue;
              final policy = await _evaluateUrlLoading(targetUri);
              if (policy == NavigationActionPolicy.ALLOW && targetUri != null) {
                await controller.loadUrl(
                  urlRequest: URLRequest(url: WebUri.uri(targetUri)),
                );
              }
              // Never spawn an external browser window.
              return false;
            },
            shouldInterceptRequest: (controller, request) async {
              if (!widget.settings.adShieldEnabled) {
                return null;
              }
              final uri = request.url.uriValue;
              if (widget.adShieldService.shouldBlockRequest(uri)) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  widget.adShieldService.recordBlockedHost(
                    uri.host,
                    widget.source.name,
                  );
                });
                return widget.adShieldService.buildSurrogateResponse(uri);
              }
              return null;
            },
          ),
        ),
        bottomNavigationBar: (!_isFullscreen && _showBottomNavbar)
            ? Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: 0,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  onDestinationSelected: (index) {
                    Navigator.of(context).pop();
                    widget.onSelectTab(index);
                  },
                  destinations: [
                    NavigationDestination(
                      icon: const Icon(Icons.home_outlined, size: 22),
                      selectedIcon: const Icon(Icons.home, size: 22),
                      label: l10n.navHome,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.add_circle_outline, size: 22),
                      selectedIcon: const Icon(Icons.add_circle, size: 22),
                      label: l10n.navAdd,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.bookmark_border_rounded, size: 22),
                      selectedIcon: const Icon(Icons.bookmark_rounded, size: 22),
                      label: l10n.navLastSeen,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.settings_outlined, size: 22),
                      selectedIcon: const Icon(Icons.settings, size: 22),
                      label: l10n.navSettings,
                    ),
                  ],
                ),
              )
            : null,
      ),
    );
  }
}

class _CrossDomainGuardDialog extends StatelessWidget {
  const _CrossDomainGuardDialog({
    required this.sourceHost,
    required this.targetHost,
  });

  final String sourceHost;
  final String targetHost;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      contentPadding: const EdgeInsets.all(24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colorScheme.tertiaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.gpp_maybe_outlined,
                  color: colorScheme.onTertiaryContainer,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.allowTemporaryRedirect,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.externalHostRequest,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.savedSource,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        sourceHost,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.targetHost,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.tertiary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        targetHost,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          fontFamily: 'monospace',
                          color: colorScheme.tertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.crossDomainBody,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: FilledButton.styleFrom(
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(l10n.block),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: FilledButton.styleFrom(
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(l10n.allowOnce),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
