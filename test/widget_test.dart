import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prewtyx/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Home, Search, Add, and Settings render per PRD and UI spec', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const PrewtyxApp());
    await tester.pumpAndSettle();

    // Top bar branding and attribution
    expect(find.text('Prewtyx'), findsOneWidget);
    expect(find.text('Made by Raihan Kaif'), findsWidgets);

    // 3-item bottom navigation
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('+ Add'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    // Unified grid shows default sources without URL subtitles or badges
    expect(find.text('Movie Sources'), findsOneWidget);
    expect(find.text('Cineby'), findsOneWidget);
    expect(find.text('https://www.cineby.app'), findsNothing);
    expect(find.text('Default'), findsNothing);
    expect(find.text('Custom'), findsNothing);

    // Collapsible search bar
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'HiAnime');
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(GridView),
        matching: find.text('HiAnime'),
      ),
      findsOneWidget,
    );
    expect(find.text('Cineby'), findsNothing);

    // Switch to Settings tab
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Dark Theme'), findsOneWidget);
    expect(find.text('Accent Color'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Bangla'), findsOneWidget);
    expect(find.text('Japanese'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Show Navbar in WebView'), 200);
    expect(find.text('Show Navbar in WebView'), findsOneWidget);
    expect(find.text('Cross-Domain Prompt'), findsOneWidget);
    expect(find.text('Ad-Shield'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Recent Blocked Hosts'), 200);
    expect(find.text('Recent Blocked Hosts'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('GitHub'), 200);
    expect(find.text('Import Sources'), findsOneWidget);
    expect(find.text('Export Sources'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('Instagram'), findsOneWidget);
    expect(find.textContaining('Donate'), findsNothing);
  });
}
