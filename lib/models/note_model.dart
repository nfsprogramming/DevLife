class NoteModel {
  final int id;
  String title;
  String body;
  String tag;
  String date;

  NoteModel({
    required this.id,
    required this.title,
    required this.body,
    required this.tag,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title, 'body': body, 'tag': tag, 'date': date};
  }

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as int,
      title: json['title'] as String,
      body: json['body'] as String? ?? '',
      tag: json['tag'] as String? ?? 'Dev',
      date: json['date'] as String? ?? 'Today',
    );
  }

  NoteModel copyWith({
    int? id,
    String? title,
    String? body,
    String? tag,
    String? date,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      tag: tag ?? this.tag,
      date: date ?? this.date,
    );
  }
}
