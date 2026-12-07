class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.preferredLanguage,
    required this.dailyGoalMinutes,
    this.level = 'beginner',
    this.onboardingCompletedAt,
  });

  final int id;
  final String name;
  final String email;
  final String preferredLanguage;
  final int dailyGoalMinutes;
  final String level;
  final DateTime? onboardingCompletedAt;

  bool get hasCompletedOnboarding => onboardingCompletedAt != null;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final completedStr = json['onboarding_completed_at'] as String?;
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      preferredLanguage: (json['preferred_language'] as String?) ?? 'en',
      dailyGoalMinutes: (json['daily_goal_minutes'] as int?) ?? 15,
      level: (json['level'] as String?) ?? 'beginner',
      onboardingCompletedAt:
          completedStr != null ? DateTime.tryParse(completedStr) : null,
    );
  }

  UserModel copyWith({
    String? name,
    String? preferredLanguage,
    int? dailyGoalMinutes,
    String? level,
    DateTime? onboardingCompletedAt,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      level: level ?? this.level,
      onboardingCompletedAt:
          onboardingCompletedAt ?? this.onboardingCompletedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'preferred_language': preferredLanguage,
      'daily_goal_minutes': dailyGoalMinutes,
      'level': level,
      'onboarding_completed_at': onboardingCompletedAt?.toIso8601String(),
    };
  }
}
