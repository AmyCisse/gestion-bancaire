class AccountModel {
  final String id;
  final String userId;
  final String accountNumber;
  final double balance;
  final String type; // 'standard', 'premium', 'vip'
  final String status; // 'active', 'suspended', 'deleted'
  final DateTime createdAt;

  AccountModel({
    required this.id,
    required this.userId,
    required this.accountNumber,
    required this.balance,
    required this.type,
    required this.status,
    required this.createdAt,
  });

  factory AccountModel.fromMap(Map<String, dynamic> map, String id) {
    return AccountModel(
      id: id,
      userId: map['userId'] ?? '',
      accountNumber: map['accountNumber'] ?? '',
      balance: (map['balance'] ?? 0).toDouble(),
      type: map['type'] ?? 'standard',
      status: map['status'] ?? 'active',
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              map['createdAt'].millisecondsSinceEpoch,
            )
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'accountNumber': accountNumber,
      'balance': balance,
      'type': type,
      'status': status,
      'createdAt': createdAt,
    };
  }

  AccountModel copyWith({double? balance, String? status}) {
    return AccountModel(
      id: id,
      userId: userId,
      accountNumber: accountNumber,
      balance: balance ?? this.balance,
      type: type,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
