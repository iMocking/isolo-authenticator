import 'enums.dart';

/// 验证记录数据模型
class VerificationLog {
  final String id;
  final String tokenId;
  final VerificationStatus status;
  final DateTime timestamp;

  const VerificationLog({
    required this.id,
    required this.tokenId,
    required this.status,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'tokenId': tokenId,
    'status': status.name,
    'timestamp': timestamp.toIso8601String(),
  };

  factory VerificationLog.fromJson(Map<String, dynamic> json) => VerificationLog(
    id: json['id'] as String,
    tokenId: json['tokenId'] as String,
    status: VerificationStatus.values.firstWhere(
      (e) => e.name == json['status'],
      orElse: () => VerificationStatus.denied,
    ),
    timestamp: DateTime.parse(json['timestamp'] as String),
  );
}
