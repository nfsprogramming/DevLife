class DevKitModel {
  final String iconText;
  final String title;
  final String category;
  final String command;
  final String description;

  const DevKitModel({
    required this.iconText,
    required this.title,
    required this.category,
    required this.command,
    this.description = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'iconText': iconText,
      'title': title,
      'category': category,
      'command': command,
      'description': description,
    };
  }

  factory DevKitModel.fromJson(Map<String, dynamic> json) {
    return DevKitModel(
      iconText: json['iconText'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      command: json['command'] as String,
      description: json['description'] as String? ?? '',
    );
  }
}
