/// Supported category types in PocketTrack.
enum CategoryType {
  income,
  expense,
  investment;

  static CategoryType fromName(String value) {
    return CategoryType.values.firstWhere(
      (e) => e.name == value,
      orElse: () =>
          throw ArgumentError.value(value, 'type', 'Unknown CategoryType'),
    );
  }
}

/// Domain model representing a transaction category.
class CategoryModel {
  const CategoryModel({
    this.id,
    required this.name,
    required this.type,
    this.iconName,
    this.isDefault = false,
    this.createdAt,
  });

  final int? id;
  final String name;
  final CategoryType type;
  final String? iconName;
  final bool isDefault;
  final DateTime? createdAt;

  CategoryModel copyWith({
    int? id,
    String? name,
    CategoryType? type,
    String? iconName,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      iconName: iconName ?? this.iconName,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
