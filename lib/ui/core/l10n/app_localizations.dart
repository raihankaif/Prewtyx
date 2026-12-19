import 'package:material_ui/material_ui.dart';

/// Application localization supporting English (en), Bangla (bn), and Japanese (ja).
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('bn'),
    Locale('ja'),
  ];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  String get _lang =>
      _strings.containsKey(locale.languageCode) ? locale.languageCode : 'en';

  String _get(String key) {
    return _strings[_lang]?[key] ?? _strings['en']![key] ?? key;
  }

  // Navigation & Top Bar
  String get headerTagline => _get('headerTagline');
  String get navHome => _get('navHome');
  String get navAdd => _get('navAdd');
  String get navLastSeen => _get('navLastSeen');
  String get navSettings => _get('navSettings');
  String get searchSourcesTooltip => _get('searchSourcesTooltip');
  String get closeSearchTooltip => _get('closeSearchTooltip');

  // Home Screen & Last Seen
  String get filterSavedSourcesHint => _get('filterSavedSourcesHint');
  String get clearSearchTooltip => _get('clearSearchTooltip');
  String get movieSources => _get('movieSources');
  String get sourceOptionsTooltip => _get('sourceOptionsTooltip');
  String get edit => _get('edit');
  String get delete => _get('delete');
  String get cancel => _get('cancel');
  String get deleteSourceTitle => _get('deleteSourceTitle');
  String deleteSourceMessage(String name) =>
      _get('deleteSourceMessage').replaceAll('{name}', name);
  String get noMatchingSources => _get('noMatchingSources');
  String get noSavedSources => _get('noSavedSources');
  String get tryDifferentSearch => _get('tryDifferentSearch');
  String get useAddTabHint => _get('useAddTabHint');
  String get lastSeen => _get('lastSeen');
  String get savedProgress => _get('savedProgress');
  String get resume => _get('resume');
  String get clearProgressTooltip => _get('clearProgressTooltip');
  String get noSavedProgress => _get('noSavedProgress');
  String get noSavedProgressHint => _get('noSavedProgressHint');
  String get clearAll => _get('clearAll');

  // Add / Edit Source Screen
  String get addMovieSource => _get('addMovieSource');
  String get editMovieSource => _get('editMovieSource');
  String get editSourceTitle => _get('editSourceTitle');
  String get saveMovieSiteSubtitle => _get('saveMovieSiteSubtitle');
  String get fixedLogoCrop => _get('fixedLogoCrop');
  String get autoCroppedSquare => _get('autoCroppedSquare');
  String get fetchingFavicon => _get('fetchingFavicon');
  String get faviconAutoFetched => _get('faviconAutoFetched');
  String get usingCustomLogoUrl => _get('usingCustomLogoUrl');
  String get sourceNameLabel => _get('sourceNameLabel');
  String get sourceNameHint => _get('sourceNameHint');
  String get sourceNameRequired => _get('sourceNameRequired');
  String get movieSiteUrlLabel => _get('movieSiteUrlLabel');
  String get invalidUrlError => _get('invalidUrlError');
  String get logoUrlOptionalLabel => _get('logoUrlOptionalLabel');
  String get logoUrlHint => _get('logoUrlHint');
  String get clearLogoUrlTooltip => _get('clearLogoUrlTooltip');
  String get saveChanges => _get('saveChanges');
  String get saveSource => _get('saveSource');
  String addedSourceMessage(String name) =>
      _get('addedSourceMessage').replaceAll('{name}', name);

  // Settings Screen
  String get settingsTitle => _get('settingsTitle');
  String get appearanceAndLanguage => _get('appearanceAndLanguage');
  String get darkTheme => _get('darkTheme');
  String get darkThemeDesc => _get('darkThemeDesc');
  String get accentColor => _get('accentColor');
  String get accentColorDesc => _get('accentColorDesc');
  String get languageTitle => _get('languageTitle');
  String get languageDesc => _get('languageDesc');
  String get webViewAndDomainGuard => _get('webViewAndDomainGuard');
  String get showNavbarInWebView => _get('showNavbarInWebView');
  String get showNavbarInWebViewDesc => _get('showNavbarInWebViewDesc');
  String get crossDomainPrompt => _get('crossDomainPrompt');
  String get crossDomainPromptDesc => _get('crossDomainPromptDesc');
  String get adShield => _get('adShield');
  String get adShieldDesc => _get('adShieldDesc');
  String get recentBlockedHosts => _get('recentBlockedHosts');
  String get clear => _get('clear');
  String get noBlockedHosts => _get('noBlockedHosts');
  String sourceLabel(String name) =>
      _get('sourceLabel').replaceAll('{name}', name);
  String get backupAndRestore => _get('backupAndRestore');
  String get importExportSources => _get('importExportSources');
  String get importExportDesc => _get('importExportDesc');
  String get importSources => _get('importSources');
  String get exportSources => _get('exportSources');
  String get sourcesExported => _get('sourcesExported');
  String get backupCopied => _get('backupCopied');
  String importedCount(int count) =>
      _get('importedCount').replaceAll('{count}', '$count');
  String get importFailed => _get('importFailed');
  String get developedBy => _get('developedBy');

  String accentName(String englishName) {
    final key = 'accent_$englishName';
    return _strings[_lang]?[key] ?? _strings['en']?[key] ?? englishName;
  }

  // WebView, Bookmark & Cross-Domain Dialog
  String get backTooltip => _get('backTooltip');
  String get hideNavbarTooltip => _get('hideNavbarTooltip');
  String get showNavbarTooltip => _get('showNavbarTooltip');
  String get saveProgressTooltip => _get('saveProgressTooltip');
  String get saveProgressTitle => _get('saveProgressTitle');
  String get progressLabelField => _get('progressLabelField');
  String get progressLabelHint => _get('progressLabelHint');
  String get save => _get('save');
  String get progressSaved => _get('progressSaved');
  String get reloadTooltip => _get('reloadTooltip');
  String get closeTooltip => _get('closeTooltip');
  String get downloadsDisabled => _get('downloadsDisabled');
  String get allowTemporaryRedirect => _get('allowTemporaryRedirect');
  String get externalHostRequest => _get('externalHostRequest');
  String get savedSource => _get('savedSource');
  String get targetHost => _get('targetHost');
  String get crossDomainBody => _get('crossDomainBody');
  String get block => _get('block');
  String get allowOnce => _get('allowOnce');

  static const Map<String, Map<String, String>> _strings =
      <String, Map<String, String>>{
    'en': <String, String>{
      'headerTagline': 'Enjoy your movie',
      'navHome': 'Home',
      'navAdd': 'Add',
      'navLastSeen': 'Last Seen',
      'navSettings': 'Settings',
      'searchSourcesTooltip': 'Search sources',
      'closeSearchTooltip': 'Close search',
      'filterSavedSourcesHint': 'Filter saved sources...',
      'clearSearchTooltip': 'Clear search',
      'movieSources': 'Movie Sources',
      'sourceOptionsTooltip': 'Source options',
      'edit': 'Edit',
      'delete': 'Delete',
      'cancel': 'Cancel',
      'deleteSourceTitle': 'Delete source',
      'deleteSourceMessage': 'Remove "{name}" from your saved sources?',
      'noMatchingSources': 'No matching sources',
      'noSavedSources': 'No saved sources',
      'tryDifferentSearch': 'Try a different search term.',
      'useAddTabHint': 'Use the Add tab to add a movie source.',
      'lastSeen': 'Last Seen',
      'savedProgress': 'Saved Progress',
      'resume': 'Resume',
      'clearProgressTooltip': 'Remove saved item',
      'noSavedProgress': 'No saved progress yet',
      'noSavedProgressHint': 'Use the bookmark icon in WebView to save where you left off.',
      'clearAll': 'Clear All',
      'addMovieSource': 'Add Movie Source',
      'editMovieSource': 'Edit Movie Source',
      'editSourceTitle': 'Edit Source',
      'saveMovieSiteSubtitle': 'Save a movie site URL to your source list',
      'fixedLogoCrop': 'Fixed 48x48 Logo Crop',
      'autoCroppedSquare': 'Auto-cropped square in Home list',
      'fetchingFavicon': 'Fetching site favicon...',
      'faviconAutoFetched': 'Auto-fetched site favicon',
      'usingCustomLogoUrl': 'Using custom Logo URL',
      'sourceNameLabel': 'Source Name',
      'sourceNameHint': 'e.g. CineVault',
      'sourceNameRequired': 'Enter a source name',
      'movieSiteUrlLabel': 'Movie Site URL',
      'invalidUrlError': 'Enter a valid HTTP or HTTPS URL',
      'logoUrlOptionalLabel': 'Logo URL (Optional)',
      'logoUrlHint': 'Leave blank to auto-fetch site favicon',
      'clearLogoUrlTooltip': 'Clear custom Logo URL',
      'saveChanges': 'Save Changes',
      'saveSource': 'Save Source',
      'addedSourceMessage': 'Added "{name}".',
      'settingsTitle': 'Settings',
      'appearanceAndLanguage': 'APPEARANCE & LANGUAGE',
      'darkTheme': 'Dark Theme',
      'darkThemeDesc': 'Material 3 dark-first cinema palette',
      'accentColor': 'Accent Color',
      'accentColorDesc': 'Customize highlight tint',
      'languageTitle': 'Language',
      'languageDesc': 'Choose app display language',
      'webViewAndDomainGuard': 'WEBVIEW & DOMAIN GUARD',
      'showNavbarInWebView': 'Show Navbar in WebView',
      'showNavbarInWebViewDesc': 'Home always keeps the 3-item bar',
      'crossDomainPrompt': 'Cross-Domain Prompt',
      'crossDomainPromptDesc': 'ON: Ask Allow/Block • OFF: Strict Lock',
      'adShield': 'Ad-Shield',
      'adShieldDesc': 'Built-in domain & CSS ad blocking',
      'recentBlockedHosts': 'Recent Blocked Hosts',
      'clear': 'Clear',
      'noBlockedHosts': 'No blocked hosts recorded in this session.',
      'sourceLabel': 'Source: {name}',
      'backupAndRestore': 'BACKUP & RESTORE',
      'importExportSources': 'Import / Export Sources',
      'importExportDesc':
          'Save or restore your movie source list locally without cloud sync.',
      'importSources': 'Import Sources',
      'exportSources': 'Export Sources',
      'sourcesExported': 'Sources exported successfully.',
      'backupCopied': 'Backup copied to clipboard.',
      'importedCount': 'Imported {count} sources.',
      'importFailed': 'Unable to import backup file.',
      'developedBy': 'Developed by Raihan Kaif',
      'accent_Indigo': 'Indigo',
      'accent_Crimson': 'Crimson',
      'accent_Emerald': 'Emerald',
      'accent_Amber': 'Amber',
      'accent_Violet': 'Violet',
      'accent_Ocean': 'Ocean',
      'accent_Soft Pink': 'Soft Pink',
      'backTooltip': 'Back',
      'hideNavbarTooltip': 'Hide navigation bar',
      'showNavbarTooltip': 'Show navigation bar',
      'saveProgressTooltip': 'Save Last Seen progress',
      'saveProgressTitle': 'Save Progress',
      'progressLabelField': 'Episode or timestamp (optional)',
      'progressLabelHint': 'e.g. S01E04 • 18:20',
      'save': 'Save',
      'progressSaved': 'Saved to Last Seen.',
      'reloadTooltip': 'Reload',
      'closeTooltip': 'Close',
      'downloadsDisabled': 'Downloads are disabled.',
      'allowTemporaryRedirect': 'Allow temporary redirect?',
      'externalHostRequest': 'External host request',
      'savedSource': 'Saved Source',
      'targetHost': 'Target Host',
      'crossDomainBody':
          'Allowing opens this host inside Prewtyx only. Your saved source remains unchanged and Chrome will not open.',
      'block': 'Block',
      'allowOnce': 'Allow Once',
    },
    'bn': <String, String>{
      'headerTagline': 'আপনার মুভি উপভোগ করুন',
      'navHome': 'হোম',
      'navAdd': 'যুক্ত করুন',
      'navLastSeen': 'সর্বশেষ',
      'navSettings': 'সেটিংস',
      'searchSourcesTooltip': 'সোর্স খুঁজুন',
      'closeSearchTooltip': 'সার্চ বন্ধ করুন',
      'filterSavedSourcesHint': 'সংরক্ষিত সোর্স ফিল্টার করুন...',
      'clearSearchTooltip': 'সার্চ মুছুন',
      'movieSources': 'মুভি সোর্স',
      'sourceOptionsTooltip': 'সোর্স অপশন',
      'edit': 'সম্পাদনা',
      'delete': 'মুছে ফেলুন',
      'cancel': 'বাতিল',
      'deleteSourceTitle': 'সোর্স মুছে ফেলুন',
      'deleteSourceMessage': '"{name}" আপনার সংরক্ষিত সোর্স তালিকা থেকে সরাবেন?',
      'noMatchingSources': 'কোনো মিল খুঁজে পাওয়া যায়নি',
      'noSavedSources': 'কোনো সংরক্ষিত সোর্স নেই',
      'tryDifferentSearch': 'অন্য কোনো শব্দ দিয়ে চেষ্টা করুন।',
      'useAddTabHint': 'নতুন মুভি সোর্স যোগ করতে যুক্ত করুন ট্যাব ব্যবহার করুন।',
      'lastSeen': 'সর্বশেষ দেখা',
      'savedProgress': 'সংরক্ষিত অগ্রগতি',
      'resume': 'চালিয়ে যান',
      'clearProgressTooltip': 'সংরক্ষিত আইটেম সরান',
      'noSavedProgress': 'এখনো কোনো অগ্রগতি সংরক্ষিত নেই',
      'noSavedProgressHint': 'কোথায় থেমেছিলেন তা সংরক্ষণ করতে ওয়েবভিউতে বুকমার্ক আইকন ব্যবহার করুন।',
      'clearAll': 'সব মুছুন',
      'addMovieSource': 'মুভি সোর্স যোগ করুন',
      'editMovieSource': 'মুভি সোর্স সম্পাদনা করুন',
      'editSourceTitle': 'সোর্স সম্পাদনা',
      'saveMovieSiteSubtitle': 'আপনার তালিকায় একটি মুভি সাইট সংরক্ষণ করুন',
      'fixedLogoCrop': 'নির্দিষ্ট 48x48 লোগো প্রিভিউ',
      'autoCroppedSquare': 'হোম গ্রিডে স্বয়ংক্রিয়ভাবে বর্গাকারে দেখানো হবে',
      'fetchingFavicon': 'সাইট ফ্যাভিকন আনা হচ্ছে...',
      'faviconAutoFetched': 'সাইট ফ্যাভিকন স্বয়ংক্রিয়ভাবে পাওয়া গেছে',
      'usingCustomLogoUrl': 'কাস্টম লোগো URL ব্যবহৃত হচ্ছে',
      'sourceNameLabel': 'সোর্সের নাম',
      'sourceNameHint': 'যেমন: CineVault',
      'sourceNameRequired': 'একটি সোর্সের নাম লিখুন',
      'movieSiteUrlLabel': 'মুভি সাইটের URL',
      'invalidUrlError': 'সঠিক HTTP বা HTTPS URL লিখুন',
      'logoUrlOptionalLabel': 'লোগো URL (ঐচ্ছিক)',
      'logoUrlHint': 'স্বয়ংক্রিয়ভাবে ফ্যাভিকন আনতে খালি রাখুন',
      'clearLogoUrlTooltip': 'কাস্টম লোগো URL মুছুন',
      'saveChanges': 'পরিবর্তন সংরক্ষণ করুন',
      'saveSource': 'সোর্স সংরক্ষণ করুন',
      'addedSourceMessage': '"{name}" যোগ করা হয়েছে।',
      'settingsTitle': 'সেটিংস',
      'appearanceAndLanguage': 'থিম ও ভাষা',
      'darkTheme': 'ডার্ক থিম',
      'darkThemeDesc': 'Material 3 ডার্ক-ফার্স্ট সিনেমা প্যালেট',
      'accentColor': 'অ্যাকসেন্ট কালার',
      'accentColorDesc': 'হাইলাইট রঙ কাস্টমাইজ করুন',
      'languageTitle': 'ভাষা',
      'languageDesc': 'অ্যাপের প্রদর্শনের ভাষা নির্বাচন করুন',
      'webViewAndDomainGuard': 'ওয়েবভিউ ও ডোমেইন গার্ড',
      'showNavbarInWebView': 'ওয়েবভিউতে নেভবার দেখান',
      'showNavbarInWebViewDesc': 'হোম স্ক্রিনে নেভবার সবসময় দৃশ্যমান',
      'crossDomainPrompt': 'ক্রস-ডোমেইন প্রম্পট',
      'crossDomainPromptDesc': 'চালু: অনুমতি/ব্লক জিজ্ঞাসা • বন্ধ: স্ট্রিক্ট লক',
      'adShield': 'Ad-Shield',
      'adShieldDesc': 'বিল্ট-ইন ডোমেইন ও CSS অ্যাড ব্লকিং',
      'recentBlockedHosts': 'সাম্প্রতিক ব্লকড হোস্ট',
      'clear': 'মুছুন',
      'noBlockedHosts': 'এই সেশনে কোনো হোস্ট ব্লক করা হয়নি।',
      'sourceLabel': 'সোর্স: {name}',
      'backupAndRestore': 'ব্যাকআপ ও রিস্টোর',
      'importExportSources': 'সোর্স ইম্পোর্ট / এক্সপোর্ট',
      'importExportDesc':
          'ক্লাউড সিঙ্ক ছাড়াই আপনার সোর্স তালিকা লোকালি সংরক্ষণ বা পুনরুদ্ধার করুন।',
      'importSources': 'ইম্পোর্ট করুন',
      'exportSources': 'এক্সপোর্ট করুন',
      'sourcesExported': 'সোর্স সফলভাবে এক্সপোর্ট হয়েছে।',
      'backupCopied': 'ব্যাকআপ ক্লিপবোর্ডে কপি করা হয়েছে।',
      'importedCount': '{count}টি সোর্স ইম্পোর্ট করা হয়েছে।',
      'importFailed': 'ব্যাকআপ ফাইল ইম্পোর্ট করা যায়নি।',
      'developedBy': 'ডেভেলপ করেছেন Raihan Kaif',
      'accent_Indigo': 'ইন্ডিগো',
      'accent_Crimson': 'ক্রিমসন',
      'accent_Emerald': 'এমেরাল্ড',
      'accent_Amber': 'অ্যাম্বার',
      'accent_Violet': 'ভায়োলেট',
      'accent_Ocean': 'ওশান',
      'accent_Soft Pink': 'হালকা গোলাপি',
      'backTooltip': 'পিছনে',
      'hideNavbarTooltip': 'নেভিগেশন বার লুকান',
      'showNavbarTooltip': 'নেভিগেশন বার দেখান',
      'saveProgressTooltip': 'সর্বশেষ দেখা অগ্রগতি সংরক্ষণ করুন',
      'saveProgressTitle': 'অগ্রগতি সংরক্ষণ করুন',
      'progressLabelField': 'পর্ব বা সময় (ঐচ্ছিক)',
      'progressLabelHint': 'যেমন: S01E04 • 18:20',
      'save': 'সংরক্ষণ',
      'progressSaved': 'সর্বশেষ দেখায় সংরক্ষিত হয়েছে।',
      'reloadTooltip': 'রিলোড',
      'closeTooltip': 'বন্ধ করুন',
      'downloadsDisabled': 'ডাউনলোড নিষ্ক্রিয় করা আছে।',
      'allowTemporaryRedirect': 'অস্থায়ী রিডাইরেক্ট অনুমোদন করবেন?',
      'externalHostRequest': 'বাহ্যিক হোস্ট অনুরোধ',
      'savedSource': 'সংরক্ষিত সোর্স',
      'targetHost': 'লক্ষ্য হোস্ট',
      'crossDomainBody':
          'অনুমোদন দিলে এই হোস্টটি শুধুমাত্র Prewtyx-এর ভেতরে খুলবে। আপনার সংরক্ষিত সোর্স অপরিবর্তিত থাকবে এবং Chrome খুলবে না।',
      'block': 'ব্লক করুন',
      'allowOnce': 'একবার অনুমতি দিন',
    },
    'ja': <String, String>{
      'headerTagline': '映画を楽しもう',
      'navHome': 'ホーム',
      'navAdd': '追加',
      'navLastSeen': '履歴',
      'navSettings': '設定',
      'searchSourcesTooltip': 'ソースを検索',
      'closeSearchTooltip': '検索を閉じる',
      'filterSavedSourcesHint': '保存済みソースを検索...',
      'clearSearchTooltip': '検索をクリア',
      'movieSources': '映画ソース',
      'sourceOptionsTooltip': 'ソースオプション',
      'edit': '編集',
      'delete': '削除',
      'cancel': 'キャンセル',
      'deleteSourceTitle': 'ソースを削除',
      'deleteSourceMessage': '"{name}" を保存済みソースから削除しますか？',
      'noMatchingSources': '一致するソースがありません',
      'noSavedSources': '保存されたソースがありません',
      'tryDifferentSearch': '別の検索語をお試しください。',
      'useAddTabHint': '「追加」タブから映画ソースを追加してください。',
      'lastSeen': '前回の続き',
      'savedProgress': '保存した進行状況',
      'resume': '再開',
      'clearProgressTooltip': '保存した項目を削除',
      'noSavedProgress': '保存された進行状況はありません',
      'noSavedProgressHint': 'WebView のブックマークアイコンから視聴位置を保存できます。',
      'clearAll': 'すべて削除',
      'addMovieSource': '映画ソースを追加',
      'editMovieSource': '映画ソースを編集',
      'editSourceTitle': 'ソースを編集',
      'saveMovieSiteSubtitle': '映画サイトのURLをソースリストに保存',
      'fixedLogoCrop': '48x48 固定ロゴプレビュー',
      'autoCroppedSquare': 'ホーム一覧で正方形に自動トリミング',
      'fetchingFavicon': 'サイトのファビコンを取得中...',
      'faviconAutoFetched': 'サイトのファビコンを自動取得しました',
      'usingCustomLogoUrl': 'カスタムロゴ URL を使用中',
      'sourceNameLabel': 'ソース名',
      'sourceNameHint': '例: CineVault',
      'sourceNameRequired': 'ソース名を入力してください',
      'movieSiteUrlLabel': '映画サイト URL',
      'invalidUrlError': '有効な HTTP または HTTPS URL を入力してください',
      'logoUrlOptionalLabel': 'ロゴ URL (任意)',
      'logoUrlHint': '空欄の場合はサイトのファビコンを自動取得',
      'clearLogoUrlTooltip': 'カスタムロゴ URL をクリア',
      'saveChanges': '変更を保存',
      'saveSource': 'ソースを保存',
      'addedSourceMessage': '"{name}" を追加しました。',
      'settingsTitle': '設定',
      'appearanceAndLanguage': '外観と言語',
      'darkTheme': 'ダークテーマ',
      'darkThemeDesc': 'Material 3 ダークファーストシネマパレット',
      'accentColor': 'アクセントカラー',
      'accentColorDesc': 'ハイライトカラーをカスタマイズ',
      'languageTitle': '言語',
      'languageDesc': 'アプリの表示言語を選択',
      'webViewAndDomainGuard': 'WebView とドメインガード',
      'showNavbarInWebView': 'WebView でナビバーを表示',
      'showNavbarInWebViewDesc': 'ホーム画面では常に3項目バーを表示',
      'crossDomainPrompt': 'クロスドメイン確認',
      'crossDomainPromptDesc': 'ON: 許可/ブロック確認 • OFF: 厳格ロック',
      'adShield': 'Ad-Shield',
      'adShieldDesc': '内蔵ドメイン＆CSS広告ブロック',
      'recentBlockedHosts': '最近ブロックしたホスト',
      'clear': 'クリア',
      'noBlockedHosts': 'このセッションでブロックされたホストはありません。',
      'sourceLabel': 'ソース: {name}',
      'backupAndRestore': 'バックアップと復元',
      'importExportSources': 'ソースのインポート / エクスポート',
      'importExportDesc': 'クラウド同期なしでソースリストをローカル保存・復元します。',
      'importSources': 'インポート',
      'exportSources': 'エクスポート',
      'sourcesExported': 'ソースをエクスポートしました。',
      'backupCopied': 'バックアップをクリップボードにコピーしました。',
      'importedCount': '{count} 件のソースをインポートしました。',
      'importFailed': 'バックアップファイルをインポートできませんでした。',
      'developedBy': '開発: Raihan Kaif',
      'accent_Indigo': 'インディゴ',
      'accent_Crimson': 'クリムゾン',
      'accent_Emerald': 'エメラルド',
      'accent_Amber': 'アンバー',
      'accent_Violet': 'バイオレット',
      'accent_Ocean': 'オーシャン',
      'accent_Soft Pink': 'ソフトピンク',
      'backTooltip': '戻る',
      'hideNavbarTooltip': 'ナビバーを隠す',
      'showNavbarTooltip': 'ナビバーを表示',
      'saveProgressTooltip': '前回の続きとして保存',
      'saveProgressTitle': '進行状況を保存',
      'progressLabelField': 'エピソードまたは時間 (任意)',
      'progressLabelHint': '例: S01E04 • 18:20',
      'save': '保存',
      'progressSaved': '前回の続きに保存しました。',
      'reloadTooltip': '再読み込み',
      'closeTooltip': '閉じる',
      'downloadsDisabled': 'ダウンロードは無効です。',
      'allowTemporaryRedirect': '一時的なリダイレクトを許可しますか？',
      'externalHostRequest': '外部ホストへのリクエスト',
      'savedSource': '保存済みソース',
      'targetHost': '移動先ホスト',
      'crossDomainBody':
          '許可すると Prewtyx 内でのみ開きます。保存済みソースは変更されず、Chrome は開きません。',
      'block': 'ブロック',
      'allowOnce': '今回のみ許可',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'bn', 'ja'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
