import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app/main.dart';
import 'package:app/screens/session_detail_screen.dart';

const keynote = 'Opening Keynote: The Future of Flutter';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear(); // asset cache otherwise leaks between tests
  });

  testWidgets('list renders 10 items', (tester) async {
    // ListView only builds rows that fit on screen, so use a tall screen.
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SessionPlannerApp());
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsNWidgets(10));
  });

  testWidgets('tapping a session opens the detail screen', (tester) async {
    await tester.pumpWidget(const SessionPlannerApp());
    await tester.pumpAndSettle();
    expect(find.byType(SessionDetailScreen), findsNothing);

    await tester.tap(find.text(keynote));
    await tester.pumpAndSettle();

    expect(find.byType(SessionDetailScreen), findsOneWidget);
    expect(find.text('Session'), findsOneWidget); // detail app bar title
    expect(find.text('Amara Okafor'), findsOneWidget); // speaker only shown here
  });

  testWidgets('bookmark a session, filter, and persist', (tester) async {
    await tester.pumpWidget(const SessionPlannerApp());
    await tester.pumpAndSettle();

    // Filter on with nothing bookmarked: empty message.
    await tester.tap(find.text('Bookmarked'));
    await tester.pumpAndSettle();
    expect(find.text('No bookmarked sessions yet'), findsOneWidget);

    // Filter off, bookmark the keynote from its detail screen.
    await tester.tap(find.text('Bookmarked'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(keynote));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bookmark'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.bookmark), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Filter on: only the keynote is listed.
    await tester.tap(find.text('Bookmarked'));
    await tester.pumpAndSettle();
    expect(find.text(keynote), findsOneWidget);
    expect(find.text('State Management Deep Dive'), findsNothing);

    // Saved to shared_preferences.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('bookmarked_session_ids'), ['s01']);
  });
}
