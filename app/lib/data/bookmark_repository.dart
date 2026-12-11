import 'package:shared_preferences/shared_preferences.dart';

/// Saves bookmarked session ids on the device so they survive app restarts.
class BookmarkRepository {
  static const _key = 'bookmarked_session_ids';

  Future<Set<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? []).toSet();
  }

  Future<void> save(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids.toList());
  }
}
