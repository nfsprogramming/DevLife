class GoalModel {
  String name;
  int progress; // 0 to 100

  GoalModel({required this.name, this.progress = 0});

  bool get isCompleted => progress >= 100;

  void stepProgress([int step = 10]) {
    if (progress >= 100) {
      progress = 0;
    } else {
      progress = (progress + step).clamp(0, 100);
    }
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'progress': progress};
  }

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    return GoalModel(
      name: json['name'] as String,
      progress: (json['progress'] as num?)?.toInt() ?? 0,
    );
  }
}
