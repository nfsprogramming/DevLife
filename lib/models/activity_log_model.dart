class ActivityLogModel {
  final String message;
  final int timestamp; // Milliseconds since epoch

  ActivityLogModel({required this.message, int? timestamp})
    : timestamp = timestamp ?? DateTime.now().millisecondsSinceEpoch;

  String get timeAgo {
    final diff = DateTime.now().millisecondsSinceEpoch - timestamp;
    final minutes = diff / 60000;
    if (minutes < 2) return 'just now';
    if (minutes < 60) return '${minutes.round()} min ago';
    final hours = minutes / 60;
    if (hours < 24) return '${hours.round()}h ago';
    final days = hours / 24;
    if (days < 2) return 'yesterday';
    return '${days.round()} days ago';
  }

  Map<String, dynamic> toJson() {
    return {'message': message, 'timestamp': timestamp};
  }

  factory ActivityLogModel.fromJson(Map<String, dynamic> json) {
    return ActivityLogModel(
      message: json['message'] as String,
      timestamp:
          json['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch,
    );
  }
}
