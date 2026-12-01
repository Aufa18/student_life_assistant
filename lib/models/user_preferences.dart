class UserPreferences {
  final int dailyTargetMinutes;
  final bool reminderEnabled;

  const UserPreferences({
    required this.dailyTargetMinutes,
    required this.reminderEnabled,
  });

  static const defaults = UserPreferences(
    dailyTargetMinutes: 30,
    reminderEnabled: false,
  );

  UserPreferences copyWith({
    int? dailyTargetMinutes,
    bool? reminderEnabled,
  }) {
    return UserPreferences(
      dailyTargetMinutes: dailyTargetMinutes ?? this.dailyTargetMinutes,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    );
  }
}