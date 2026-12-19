import 'package:flutter/foundation.dart';

/// Lightweight bookmark for resuming the last watched URL and optional label.
@immutable
class LastSeenBookmark {
  const LastSeenBookmark({
    required this.sourceId,
    required this.sourceName,
    required this.url,
    required this.label,
    required this.updatedAt,
  });

  final String sourceId;
  final String sourceName;
  final String url;
  final String label;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'sourceId': sourceId,
      'sourceName': sourceName,
      'url': url,
      'label': label,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory LastSeenBookmark.fromJson(Map<String, dynamic> json) {
    return LastSeenBookmark(
      sourceId: (json['sourceId'] ?? '').toString(),
      sourceName: (json['sourceName'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      updatedAt: DateTime.tryParse((json['updatedAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LastSeenBookmark &&
        other.sourceId == sourceId &&
        other.sourceName == sourceName &&
        other.url == url &&
        other.label == label &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode =>
      Object.hash(sourceId, sourceName, url, label, updatedAt);
}
