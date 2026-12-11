import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import 'session_list_screen.dart' show formatTime;

class SessionDetailScreen extends StatefulWidget {
  final Session session;
  final bool initiallyBookmarked;

  /// Called when the user taps the bookmark button, with the new value.
  final ValueChanged<bool> onBookmarkChanged;

  const SessionDetailScreen({
    super.key,
    required this.session,
    required this.initiallyBookmarked,
    required this.onBookmarkChanged,
  });

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  late bool _bookmarked = widget.initiallyBookmarked;

  void _toggle() {
    setState(() => _bookmarked = !_bookmarked);
    widget.onBookmarkChanged(_bookmarked);
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Session'),
        actions: [
          IconButton(
            icon: Icon(_bookmarked ? Icons.bookmark : Icons.bookmark_border),
            tooltip: _bookmarked ? 'Remove bookmark' : 'Bookmark',
            onPressed: _toggle,
          ),
        ],
      ),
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
