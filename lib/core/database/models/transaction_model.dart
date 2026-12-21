/// Supported transaction types in PocketTrack.
enum TransactionType {
  income,
  expense,
  transfer,
  investment;

  static TransactionType fromName(String value) {
    return TransactionType.values.firstWhere(
      (e) => e.name == value,
      orElse: () =>
          throw ArgumentError.value(value, 'type', 'Unknown TransactionType'),
    );
  }
}

/// Domain model representing a financial transaction.
/// Monetary amounts are stored as integer paise.
class TransactionModel {
  const TransactionModel({
    this.id,
    required this.type,
    required this.amountPaise,
    required this.accountId,
    this.toAccountId,
    this.categoryId,
    required this.title,
    this.sender,
    this.note,
    required this.transactionDate,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final TransactionType type;
  final int amountPaise;
  final int accountId;
  final int? toAccountId;
  final int? categoryId;
  final String title;
  final String? sender;
  final String? note;
  final DateTime transactionDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TransactionModel copyWith({
    int? id,
    TransactionType? type,
    int? amountPaise,
    int? accountId,
    int? toAccountId,
    int? categoryId,
    String? title,
    String? sender,
    String? note,
    DateTime? transactionDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      amountPaise: amountPaise ?? this.amountPaise,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      sender: sender ?? this.sender,
      note: note ?? this.note,
      transactionDate: transactionDate ?? this.transactionDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
