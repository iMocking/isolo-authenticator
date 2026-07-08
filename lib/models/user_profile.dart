class UserProfile {
  final String codename;
  final int level;
  final String clearance;
  final int xp;
  final int missions;
  final int streak;
  final String rank;
  final String operativeSince;

  UserProfile({
    required this.codename,
    required this.level,
    required this.clearance,
    required this.xp,
    required this.missions,
    required this.streak,
    required this.rank,
    required this.operativeSince,
  });

  UserProfile copyWith({
    String? codename,
    int? level,
    String? clearance,
    int? xp,
    int? missions,
    int? streak,
    String? rank,
    String? operativeSince,
  }) {
    return UserProfile(
      codename: codename ?? this.codename,
      level: level ?? this.level,
      clearance: clearance ?? this.clearance,
      xp: xp ?? this.xp,
      missions: missions ?? this.missions,
      streak: streak ?? this.streak,
      rank: rank ?? this.rank,
      operativeSince: operativeSince ?? this.operativeSince,
    );
  }
}
