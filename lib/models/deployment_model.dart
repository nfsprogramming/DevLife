class DeploymentModel {
  final int id;
  String name;
  String platform; // 'Vercel', 'Render', 'GitHub', 'Railway'
  String url;
  String status; // 'Live', 'Building', 'Down', 'Not set'

  DeploymentModel({
    required this.id,
    required this.name,
    required this.platform,
    required this.url,
    this.status = 'Not set',
  });

  void cycleStatus() {
    const statuses = ['Not set', 'Building', 'Live', 'Down'];
    final currentIndex = statuses.indexOf(status);
    if (currentIndex == -1) {
      status = 'Not set';
    } else {
      status = statuses[(currentIndex + 1) % statuses.length];
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'platform': platform,
      'url': url,
      'status': status,
    };
  }

  factory DeploymentModel.fromJson(Map<String, dynamic> json) {
    return DeploymentModel(
      id: json['id'] as int,
      name: json['name'] as String,
      platform: json['platform'] as String? ?? 'Vercel',
      url: json['url'] as String? ?? '',
      status: json['status'] as String? ?? 'Not set',
    );
  }

  DeploymentModel copyWith({
    int? id,
    String? name,
    String? platform,
    String? url,
    String? status,
  }) {
    return DeploymentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      platform: platform ?? this.platform,
      url: url ?? this.url,
      status: status ?? this.status,
    );
  }
}
