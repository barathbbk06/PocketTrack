/// Supported wallet / payment account types in PocketTrack.
enum AccountType {
  cash,
  bank,
  upi,
  other;

  static AccountType fromName(String value) {
    return AccountType.values.firstWhere(
      (e) => e.name == value,
      orElse: () =>
          throw ArgumentError.value(value, 'type', 'Unknown AccountType'),
    );
  }
}

/// Domain model representing a wallet or payment account.
/// Monetary values are stored as integer paise.
class AccountModel {
  const AccountModel({
    this.id,
    required this.name,
    required this.type,
    this.initialBalancePaise = 0,
    this.isArchived = false,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String name;
  final AccountType type;
  final int initialBalancePaise;
  final bool isArchived;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  AccountModel copyWith({
    int? id,
    String? name,
    AccountType? type,
    int? initialBalancePaise,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      initialBalancePaise: initialBalancePaise ?? this.initialBalancePaise,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
