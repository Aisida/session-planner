import 'package:material_ui/material_ui.dart';

import 'screens/session_list_screen.dart';

void main() => runApp(const SessionPlannerApp());

class SessionPlannerApp extends StatelessWidget {
  const SessionPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Session Planner',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.indigo)),
      home: const SessionListScreen(),
    );
  }
}
