import 'dart:convert';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prewtyx/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Home, Add, Last Seen tab, Settings, and l10n work per PRD', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'prewtyx_last_seen_list_v1': jsonEncode(<Map<String, dynamic>>[
        <String, dynamic>{
          'sourceId': 'default-movieboxhd',
          'sourceName': 'MovieBoxHD',
          'url': 'https://movieboxhd.net/watch/99',
          'label': 'S01E04 • 18:20',
          'updatedAt': '2026-12-19T12:00:00.000Z',
        },
        <String, dynamic>{
          'sourceId': 'default-viki',
          'sourceName': 'Viki',
          'url': 'https://www.viki.com/watch/12',
          'label': 'E02 • 05:10',
          'updatedAt': '2026-12-19T11:00:00.000Z',
        },
      ]),
    });

    await tester.pumpWidget(const PrewtyxApp());
    await tester.pumpAndSettle();

    // Top bar branding, SVG header logo, and localized tagline (not Raihan Kaif)
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.text('Prewtyx'), findsOneWidget);
    expect(find.text('Enjoy your movie'), findsOneWidget);
    expect(find.text('Made by Raihan Kaif'), findsNothing);

    // Home stays clean without Last Seen cards
    expect(find.text('MovieBoxHD • S01E04 • 18:20'), findsNothing);

    // 4-item bottom navigation
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Last Seen'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    // Unified grid shows default sources without URL subtitles or badges
    expect(find.text('Movie Sources'), findsOneWidget);
    expect(find.text('MovieBoxHD'), findsOneWidget);
    expect(find.text('https://movieboxhd.net/'), findsNothing);
    expect(find.text('Default'), findsNothing);
    expect(find.text('Custom'), findsNothing);

    // Collapsible search bar
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Viki');
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(GridView),
        matching: find.text('Viki'),
      ),
      findsOneWidget,
    );
    expect(find.text('MovieBoxHD'), findsNothing);

    // Switch to Last Seen tab and verify both saved items appear
    await tester.tap(find.text('Last Seen'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Progress'), findsOneWidget);
    expect(find.text('MovieBoxHD • S01E04 • 18:20'), findsOneWidget);
    expect(find.text('Viki • E02 • 05:10'), findsOneWidget);
    expect(find.text('Resume'), findsNWidgets(2));

    // Switch to Add tab and verify custom Logo URL override indicator
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Add Movie Source'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Leave blank to auto-fetch site favicon',
      ),
      'https://example.com/custom.png',
    );
    await tester.pumpAndSettle();
    expect(find.text('Using custom Logo URL'), findsOneWidget);

    // Switch to Settings tab and verify credits remain in Settings
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Dark Theme'), findsOneWidget);
    expect(find.text('Accent Color'), findsOneWidget);
    expect(find.bySemanticsLabel('Soft Pink'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Soft Pink'));
    await tester.pumpAndSettle();
    expect(find.text('Soft Pink'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Bangla'), findsOneWidget);
    expect(find.text('Japanese'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Show Navbar in WebView'), 200);
    expect(find.text('Show Navbar in WebView'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Cross-Domain Prompt'), 200);
    expect(find.text('Cross-Domain Prompt'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Ad-Shield'), 200);
    expect(find.text('Ad-Shield'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Recent Blocked Hosts'), 200);
    expect(find.text('Recent Blocked Hosts'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('GitHub'), 200);
    expect(find.text('Import Sources'), findsOneWidget);
    expect(find.text('Export Sources'), findsOneWidget);
    expect(find.text('Developed by Raihan Kaif'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('Instagram'), findsOneWidget);
    expect(find.textContaining('Donate'), findsNothing);

    // Switch language to Japanese and verify live UI localization
    await tester.scrollUntilVisible(find.text('Japanese'), -200);
    await tester.tap(find.text('Japanese'));
    await tester.pumpAndSettle();
    expect(find.text('ホーム'), findsOneWidget);
    expect(find.text('履歴'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('ダークテーマ'), -200);
    expect(find.text('ダークテーマ'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('開発: Raihan Kaif'), 200);
    expect(find.text('開発: Raihan Kaif'), findsOneWidget);

    // Switch language to Bangla and verify live UI localization
    await tester.scrollUntilVisible(find.text('Bangla'), -200);
    await tester.tap(find.text('Bangla'));
    await tester.pumpAndSettle();
    expect(find.text('হোম'), findsOneWidget);
    expect(find.text('সর্বশেষ'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('ডার্ক থিম'), -200);
    expect(find.text('ডার্ক থিম'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('ডেভেলপ করেছেন Raihan Kaif'), 200);
    expect(find.text('ডেভেলপ করেছেন Raihan Kaif'), findsOneWidget);
  });
}
