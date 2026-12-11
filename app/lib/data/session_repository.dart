import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/session.dart';

class SessionRepository {
  Future<List<Session>> loadSessions() async {
    final raw = await rootBundle.loadString('assets/sessions.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Session.fromJson(e as Map<String, dynamic>)).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }
}
