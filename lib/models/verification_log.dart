import 'enums.dart';

class VerificationLog {
  final String id;
  final String tokenId;
  final VerificationStatus status;
  final DateTime timestamp;

  VerificationLog({
    required this.id,
    required this.tokenId,
    required this.status,
    required this.timestamp,
  });
}
