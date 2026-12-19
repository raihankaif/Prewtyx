import 'dart:collection';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prewtyx/data/services/ad_shield_service.dart';
import 'package:prewtyx/data/services/domain_guard_service.dart';
import 'package:prewtyx/domain/models/app_settings.dart';
import 'package:prewtyx/domain/models/movie_source.dart';

/// Locked-down Movie WebView screen with Domain Guard, Ad-Shield, and
/// step-by-step history back navigation.
class WebViewScreen extends StatefulWidget {
  const WebViewScreen({
    super.key,
    required this.source,
    required this.settings,
    required this.adShieldService,
    required this.domainGuardService,
    required this.onSelectTab,
  });

  final MovieSource source;
  final AppSettings settings;
  final AdShieldService adShieldService;
  final DomainGuardService domainGuardService;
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
  void didUpdateWidget(covariant WebViewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings.showNavbarInWebView !=
        widget.settings.showNavbarInWebView) {
      _showBottomNavbar = widget.settings.showNavbarInWebView;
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
                  tooltip: 'Back',
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _handleBackNavigation,
                ),
                title: Text(
                  widget.source.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: IconButton.filledTonal(
                      tooltip: _showBottomNavbar
                          ? 'Hide navigation bar'
                          : 'Show navigation bar',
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
                    tooltip: 'Reload',
                    icon: const Icon(Icons.refresh),
                    onPressed: () => _controller?.reload(),
                  ),
                  IconButton(
                    tooltip: 'Close',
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
              url: WebUri(widget.source.url),
            ),
            initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true,
              domStorageEnabled: true,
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
            onEnterFullscreen: (controller) {
              if (!mounted) return;
              setState(() {
                _isFullscreen = true;
              });
            },
            onExitFullscreen: (controller) {
              if (!mounted) return;
              setState(() {
                _isFullscreen = false;
              });
            },
            // Downloads are strictly disabled in V1.
            onDownloadStartRequest: (controller, request) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Downloads are disabled.'),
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
                  onDestinationSelected: (index) {
                    Navigator.of(context).pop();
                    widget.onSelectTab(index);
                  },
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.add_circle_outline),
                      selectedIcon: Icon(Icons.add_circle),
                      label: '+ Add',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings),
                      label: 'Settings',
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
                      'Allow temporary redirect?',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'External host request',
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
                      'Saved Source',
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
                      'Target Host',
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
            'Allowing opens this host inside Prewtyx only. Your saved source remains unchanged and Chrome will not open.',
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
                  child: const Text('Block'),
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
                  child: const Text('Allow Once'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
