class Session {
  final String id;
  final String title;
  final String speaker;
  final String room;
  final DateTime startTime;

  const Session({
    required this.id,
    required this.title,
    required this.speaker,
    required this.room,
    required this.startTime,
  });

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id'] as String,
      title: json['title'] as String,
      speaker: json['speaker'] as String,
      room: json['room'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'speaker': speaker,
    'room': room,
    'startTime': startTime.toIso8601String(),
  };
}
