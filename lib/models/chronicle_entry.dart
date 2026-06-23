class ChronicleEntry {
  final String id;
  final String type; // launch | victory | defeat | recruit | levelup
  final String text;
  final DateTime date;

  const ChronicleEntry({
    required this.id,
    required this.type,
    required this.text,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'text': text,
        'date': date.toIso8601String(),
      };

  factory ChronicleEntry.fromJson(Map<String, dynamic> json) => ChronicleEntry(
        id: json['id'] as String,
        type: json['type'] as String,
        text: json['text'] as String,
        date: DateTime.parse(json['date'] as String),
      );
}
