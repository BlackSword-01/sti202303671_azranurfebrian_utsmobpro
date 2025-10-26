class JournalEntry {
  String id;
  String title;
  String description;
  String date;
  String time;
  String? imagePath;

  JournalEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    this.imagePath,
  });

  factory JournalEntry.fromJson(Map<String, dynamic> j) => JournalEntry(
        id: j['id'] as String,
        title: j['title'] as String,
        description: j['description'] as String,
        date: j['date'] as String,
        time: j['time'] as String,
        imagePath: j['imagePath'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'date': date,
        'time': time,
        'imagePath': imagePath,
      };
}