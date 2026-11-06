class TaskModel {
  final int id;
  String title;
  String when; // 'Today', 'Tomorrow', 'Upcoming'
  String time;
  String category; // 'Dev', 'Study', 'Flutter', 'Design', 'Build'
  String priority; // 'High', 'Medium', 'Low'
  bool isDone;

  TaskModel({
    required this.id,
    required this.title,
    required this.when,
    this.time = '',
    required this.category,
    required this.priority,
    this.isDone = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'when': when,
      'time': time,
      'category': category,
      'priority': priority,
      'isDone': isDone,
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as int,
      title: json['title'] as String,
      when: json['when'] as String? ?? 'Today',
      time: json['time'] as String? ?? '',
      category: json['category'] as String? ?? 'Dev',
      priority: json['priority'] as String? ?? 'Medium',
      isDone: json['isDone'] as bool? ?? false,
    );
  }

  TaskModel copyWith({
    int? id,
    String? title,
    String? when,
    String? time,
    String? category,
    String? priority,
    bool? isDone,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      when: when ?? this.when,
      time: time ?? this.time,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isDone: isDone ?? this.isDone,
    );
  }
}
