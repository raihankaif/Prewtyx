import 'package:flutter/foundation.dart';

/// Record of a host blocked by Ad-Shield during WebView sessions.
@immutable
class BlockedHostEntry {
  const BlockedHostEntry({
    required this.host,
    required this.timestamp,
    required this.sourceName,
  });

  final String host;
  final DateTime timestamp;
  final String sourceName;
}
