import 'package:material_ui/material_ui.dart';

import '../data/bookmark_repository.dart';
import '../data/session_repository.dart';
import '../models/session.dart';
import 'session_detail_screen.dart';

class SessionListScreen extends StatefulWidget {
  const SessionListScreen({super.key});

  @override
  State<SessionListScreen> createState() => _SessionListScreenState();
}

class _SessionListScreenState extends State<SessionListScreen> {
  final _bookmarkRepo = BookmarkRepository();
  late final Future<List<Session>> _sessions;
  Set<String> _bookmarks = {};
  bool _showBookmarkedOnly = false;

  @override
  void initState() {
    super.initState();
    _sessions = SessionRepository().loadSessions(); // runs once
    _bookmarkRepo.load().then((ids) {
      if (mounted) setState(() => _bookmarks = ids);
    });
  }

  void _setBookmarked(String id, bool bookmarked) {
    setState(() {
      _bookmarks = {..._bookmarks};
      bookmarked ? _bookmarks.add(id) : _bookmarks.remove(id);
    });
    _bookmarkRepo.save(_bookmarks);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sessions')),
      body: FutureBuilder<List<Session>>(
        future: _sessions,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Could not load sessions:\n${snapshot.error}'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final sessions = _showBookmarkedOnly
              ? snapshot.data!.where((s) => _bookmarks.contains(s.id)).toList()
              : snapshot.data!;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FilterChip(
                    label: const Text('Bookmarked'),
                    avatar: const Icon(Icons.bookmark, size: 18),
                    showCheckmark: false, // avatar icon already marks it
                    selected: _showBookmarkedOnly,
                    onSelected: (v) => setState(() => _showBookmarkedOnly = v),
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: sessions.isEmpty
                    ? const Center(child: Text('No bookmarked sessions yet'))
                    : ListView.separated(
                        itemCount: sessions.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, i) => _tile(context, sessions[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _tile(BuildContext context, Session s) {
    final bookmarked = _bookmarks.contains(s.id);
    return ListTile(
      leading: Text(
        formatTime(s.startTime),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      title: Text(s.title),
      subtitle: Text(s.room),
      trailing: Icon(bookmarked ? Icons.bookmark : Icons.chevron_right),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SessionDetailScreen(
            session: s,
            initiallyBookmarked: bookmarked,
            onBookmarkChanged: (v) => _setBookmarked(s.id, v),
          ),
        ),
      ),
    );
  }
}

String formatTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
