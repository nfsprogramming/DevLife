class ProjectModel {
  final int id;
  String name;
  String subtitle;
  String techStack;
  String status; // 'Active', 'Planned', 'Completed'
  int progress; // 0 to 100
  String repo;
  String description;
  int updatedAt;
  String progressConfidence;
  bool isVerified;
  String lastAudited;

  ProjectModel({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.techStack,
    required this.status,
    required this.progress,
    this.repo = '',
    this.description = '',
    int? updatedAt,
    this.progressConfidence = 'Estimated',
    this.isVerified = false,
    this.lastAudited = '',
  }) : updatedAt = updatedAt ?? DateTime.now().millisecondsSinceEpoch;

  String get abbreviation {
    final clean = name.replaceAll(RegExp(r'[^A-Za-z]'), '');
    if (clean.length >= 2) {
      return clean.substring(0, 2).toUpperCase();
    } else if (clean.isNotEmpty) {
      return clean.toUpperCase();
    }
    return 'PR';
  }

  String get fullRepoUrl {
    if (repo.isEmpty) return '';
    if (repo.startsWith('http')) return repo;
    return 'https://github.com/nfsprogramming/$repo';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'subtitle': subtitle,
      'techStack': techStack,
      'status': status,
      'progress': progress,
      'repo': repo,
      'description': description,
      'updatedAt': updatedAt,
      'progressConfidence': progressConfidence,
      'isVerified': isVerified,
      'lastAudited': lastAudited,
    };
  }

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'] as int,
      name: json['name'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      techStack: json['techStack'] as String? ?? '',
      status: json['status'] as String? ?? 'Planned',
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      repo: json['repo'] as String? ?? '',
      description: json['description'] as String? ?? '',
      updatedAt:
          json['updatedAt'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      progressConfidence: json['progressConfidence'] as String? ?? 'Estimated',
      isVerified: json['isVerified'] as bool? ?? false,
      lastAudited: json['lastAudited'] as String? ?? '',
    );
  }

  ProjectModel copyWith({
    int? id,
    String? name,
    String? subtitle,
    String? techStack,
    String? status,
    int? progress,
    String? repo,
    String? description,
    int? updatedAt,
    String? progressConfidence,
    bool? isVerified,
    String? lastAudited,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      techStack: techStack ?? this.techStack,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      repo: repo ?? this.repo,
      description: description ?? this.description,
      updatedAt: updatedAt ?? this.updatedAt,
      progressConfidence: progressConfidence ?? this.progressConfidence,
      isVerified: isVerified ?? this.isVerified,
      lastAudited: lastAudited ?? this.lastAudited,
    );
  }
}
