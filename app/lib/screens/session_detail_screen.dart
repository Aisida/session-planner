import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import 'session_list_screen.dart' show formatTime;

class SessionDetailScreen extends StatelessWidget {
  final Session session;
  const SessionDetailScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Session')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(session.title, style: text.headlineSmall),
            const SizedBox(height: 16),
            _row(Icons.person, session.speaker),
            _row(Icons.schedule, formatTime(session.startTime)),
            _row(Icons.room, session.room),
          ],
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [Icon(icon, size: 20), const SizedBox(width: 12), Text(label)],
    ),
  );
}
