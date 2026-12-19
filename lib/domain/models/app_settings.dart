import 'package:material_ui/material_ui.dart';

/// Supported language options listed in Settings.
enum AppLanguage {
  english('English', Locale('en')),
  bangla('Bangla', Locale('bn')),
  japanese('Japanese', Locale('ja'));

  const AppLanguage(this.label, this.locale);

  final String label;
  final Locale locale;

  static AppLanguage fromName(String? value) {
    for (final lang in AppLanguage.values) {
      if (lang.name == value || lang.label == value) {
        return lang;
      }
    }
    return AppLanguage.english;
  }
}

/// Immutable application settings persisted locally.
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.accentColorValue = 0xFF6750A4,
    this.language = AppLanguage.english,
    this.showNavbarInWebView = true,
    this.crossDomainPrompt = true,
    this.adShieldEnabled = true,
  });

  final ThemeMode themeMode;
  final int accentColorValue;
  final AppLanguage language;
  final bool showNavbarInWebView;
  final bool crossDomainPrompt;
  final bool adShieldEnabled;

  Color get accentColor => Color(accentColorValue);

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? accentColorValue,
    AppLanguage? language,
    bool? showNavbarInWebView,
    bool? crossDomainPrompt,
    bool? adShieldEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      language: language ?? this.language,
      showNavbarInWebView: showNavbarInWebView ?? this.showNavbarInWebView,
      crossDomainPrompt: crossDomainPrompt ?? this.crossDomainPrompt,
      adShieldEnabled: adShieldEnabled ?? this.adShieldEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'themeMode': themeMode == ThemeMode.light ? 'light' : 'dark',
      'accentColorValue': accentColorValue,
      'language': language.name,
      'showNavbarInWebView': showNavbarInWebView,
      'crossDomainPrompt': crossDomainPrompt,
      'adShieldEnabled': adShieldEnabled,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawTheme = json['themeMode']?.toString();
    return AppSettings(
      themeMode: rawTheme == 'light' ? ThemeMode.light : ThemeMode.dark,
      accentColorValue:
          (json['accentColorValue'] as int?) ?? 0xFF6750A4,
      language: AppLanguage.fromName(json['language']?.toString()),
      showNavbarInWebView: (json['showNavbarInWebView'] as bool?) ?? true,
      crossDomainPrompt: (json['crossDomainPrompt'] as bool?) ?? true,
      adShieldEnabled: (json['adShieldEnabled'] as bool?) ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.themeMode == themeMode &&
        other.accentColorValue == accentColorValue &&
        other.language == language &&
        other.showNavbarInWebView == showNavbarInWebView &&
        other.crossDomainPrompt == crossDomainPrompt &&
        other.adShieldEnabled == adShieldEnabled;
  }

  @override
  int get hashCode => Object.hash(
        themeMode,
        accentColorValue,
        language,
        showNavbarInWebView,
        crossDomainPrompt,
        adShieldEnabled,
      );
}
