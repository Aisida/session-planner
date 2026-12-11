import 'package:flutter_test/flutter_test.dart';

import 'package:app/models/session.dart';

void main() {
  test('Session.fromJson parses every field', () {
    final session = Session.fromJson({
      'id': 's02',
      'title': 'State Management Deep Dive',
      'speaker': 'Liam Chen',
      'room': 'Room A',
      'startTime': '2027-03-15T10:00:00',
    });

    expect(session.id, 's02');
    expect(session.title, 'State Management Deep Dive');
    expect(session.speaker, 'Liam Chen');
    expect(session.room, 'Room A');
    expect(session.startTime, DateTime(2027, 3, 15, 10));
  });
}
