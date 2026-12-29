class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    this.isGuest = false,
  });

  final String name;
  final String email;
  final bool isGuest;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final list = parts.toList();
    if (list.isEmpty) return 'W';
    if (list.length == 1) return list.first.substring(0, 1).toUpperCase();
    return (list.first[0] + list.last[0]).toUpperCase();
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'isGuest': isGuest,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'] as String? ?? 'Learner',
    email: json['email'] as String? ?? '',
    isGuest: json['isGuest'] as bool? ?? false,
  );
}
