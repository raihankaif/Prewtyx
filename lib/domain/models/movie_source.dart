import 'package:flutter/foundation.dart';

/// Immutable representation of a saved movie streaming source.
@immutable
class MovieSource {
  const MovieSource({
    required this.id,
    required this.name,
    required this.url,
    required this.logoUrl,
  });

  final String id;
  final String name;
  final String url;
  final String logoUrl;

  MovieSource copyWith({
    String? id,
    String? name,
    String? url,
    String? logoUrl,
  }) {
    return MovieSource(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      logoUrl: logoUrl ?? this.logoUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'url': url,
      'logoUrl': logoUrl,
    };
  }

  factory MovieSource.fromJson(Map<String, dynamic> json) {
    return MovieSource(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
      logoUrl: (json['logoUrl'] ?? '').toString(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MovieSource &&
        other.id == id &&
        other.name == name &&
        other.url == url &&
        other.logoUrl == logoUrl;
  }

  @override
  int get hashCode => Object.hash(id, name, url, logoUrl);
}
