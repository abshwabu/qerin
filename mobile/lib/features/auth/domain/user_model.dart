class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.preferredLanguage,
    required this.dailyGoalMinutes,
  });

  final int id;
  final String name;
  final String email;
  final String preferredLanguage;
  final int dailyGoalMinutes;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      preferredLanguage: (json['preferred_language'] as String?) ?? 'en',
      dailyGoalMinutes: (json['daily_goal_minutes'] as int?) ?? 15,
    );
  }

  UserModel copyWith({
    String? name,
    String? preferredLanguage,
    int? dailyGoalMinutes,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
    );
  }
}
