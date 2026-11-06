class UserModel {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final String authProvider; // 'google'
  final int loginTimestamp;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.authProvider = 'google',
    required this.loginTimestamp,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return 'U';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
  }

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty && parts[0].isNotEmpty ? parts[0] : name;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'authProvider': authProvider,
      'loginTimestamp': loginTimestamp,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id:
          json['id'] as String? ??
          'user_${DateTime.now().millisecondsSinceEpoch}',
      name: json['name'] as String? ?? 'Developer',
      email: json['email'] as String? ?? 'dev@example.com',
      photoUrl: json['photoUrl'] as String?,
      authProvider: json['authProvider'] as String? ?? 'google',
      loginTimestamp:
          json['loginTimestamp'] as int? ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? photoUrl,
    String? authProvider,
    int? loginTimestamp,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      authProvider: authProvider ?? this.authProvider,
      loginTimestamp: loginTimestamp ?? this.loginTimestamp,
    );
  }
}
