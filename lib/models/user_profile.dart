/// 用户档案数据模型
class UserProfile {
  final String codename;
  final int level;
  final String clearance;
  final int xp;
  final int missions;
  final int streak;
  final String rank;
  final String operativeSince;

  const UserProfile({
    this.codename = 'OPERATOR-X',
    this.level = 1,
    this.clearance = 'ALPHA',
    this.xp = 0,
    this.missions = 0,
    this.streak = 0,
    this.rank = 'RECRUIT',
    this.operativeSince = '',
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

  Map<String, dynamic> toJson() => {
    'codename': codename,
    'level': level,
    'clearance': clearance,
    'xp': xp,
    'missions': missions,
    'streak': streak,
    'rank': rank,
    'operativeSince': operativeSince,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    codename: json['codename'] as String? ?? 'OPERATOR-X',
    level: json['level'] as int? ?? 1,
    clearance: json['clearance'] as String? ?? 'ALPHA',
    xp: json['xp'] as int? ?? 0,
    missions: json['missions'] as int? ?? 0,
    streak: json['streak'] as int? ?? 0,
    rank: json['rank'] as String? ?? 'RECRUIT',
    operativeSince: json['operativeSince'] as String? ?? '',
  );
}
