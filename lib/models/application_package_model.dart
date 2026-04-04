
/// Model representing a Verified Application Package (VAP)
/// This is used to create a tamper-proof record of a scheme application
/// which is stored on the blockchain.
class VerifiedApplicationPackage {
  final String user;
  final String scheme;
  final bool documentsVerified;
  final DateTime timestamp;
  final String? txId; // Transaction ID on the blockchain

  VerifiedApplicationPackage({
    required this.user,
    required this.scheme,
    this.documentsVerified = true,
    required this.timestamp,
    this.txId,
  });

  /// Factory constructor to create from JSON
  factory VerifiedApplicationPackage.fromJson(Map<String, dynamic> json) {
    return VerifiedApplicationPackage(
      user: (json['user'] ?? json['full_name']) as String? ?? 'Unknown User',
      scheme: (json['scheme'] ?? json['scheme_name']) as String? ?? 'Unknown Scheme',
      documentsVerified: json['documents_verified'] as bool? ?? json['documentsVerified'] as bool? ?? true,
      timestamp: DateTime.parse((json['timestamp'] ?? json['created_at'] ?? DateTime.now().toIso8601String()) as String),
      txId: (json['txId'] ?? json['tx_id'] ?? json['transaction_id']) as String?,
    );
  }

  /// Convert model to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'user': user,
      'scheme': scheme,
      'documents_verified': documentsVerified,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Create a copy of the package with a transaction ID
  VerifiedApplicationPackage withTxId(String txId) {
    return VerifiedApplicationPackage(
      user: user,
      scheme: scheme,
      documentsVerified: documentsVerified,
      timestamp: timestamp,
      txId: txId,
    );
  }
}
