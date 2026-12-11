import 'package:flutter_test/flutter_test.dart';

import 'package:app/main.dart';

void main() {
  testWidgets('shows sessions and opens detail on tap', (tester) async {
    await tester.pumpWidget(const SessionPlannerApp());
    await tester.pumpAndSettle();

    expect(find.text('Sessions'), findsOneWidget);
    expect(find.text('Opening Keynote: The Future of Flutter'), findsOneWidget);

    await tester.tap(find.text('Opening Keynote: The Future of Flutter'));
    await tester.pumpAndSettle();

    expect(find.text('Amara Okafor'), findsOneWidget);
    expect(find.text('Main Hall'), findsOneWidget);
  });
}
