import 'package:url_launcher/url_launcher.dart';

/// Developer attribution constants and safe external credit link launcher.
class DeveloperCredits {
  static const String appTitle = 'Prewtyx';
  static const String appVersion = 'v1.7.1';
  static const String attribution = 'Developed by Raihan Kaif';
  static const String githubUrl = 'https://github.com/raihankaif';
  static const String instagramUrl = 'https://instagram.com/raihan_kaif';

  static Future<void> openGitHub() => _launchCreditUrl(githubUrl);

  static Future<void> openInstagram() => _launchCreditUrl(instagramUrl);

  static Future<void> _launchCreditUrl(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
