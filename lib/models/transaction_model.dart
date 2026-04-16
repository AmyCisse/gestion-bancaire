class TransactionModel {
  final String id;
  final String fromAccountId;
  final String toAccountId;
  final double amount;
  final double fees;
  final String type; // 'transfer', 'credit', 'debit'
  final String status; // 'success', 'failed', 'pending'
  final DateTime createdAt;
  final String? description;

  TransactionModel({
    required this.id,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amount,
    required this.fees,
    required this.type,
    required this.status,
    required this.createdAt,
    this.description,
  });

  double get totalAmount => amount + fees;

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    return TransactionModel(
      id: id,
      fromAccountId: map['fromAccountId'] ?? '',
      toAccountId: map['toAccountId'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      fees: (map['fees'] ?? 0).toDouble(),
      type: map['type'] ?? 'transfer',
      status: map['status'] ?? 'success',
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              map['createdAt'].millisecondsSinceEpoch,
            )
          : DateTime.now(),
      description: map['description'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fromAccountId': fromAccountId,
      'toAccountId': toAccountId,
      'amount': amount,
      'fees': fees,
      'type': type,
      'status': status,
      'createdAt': createdAt,
      'description': description,
    };
  }
}
