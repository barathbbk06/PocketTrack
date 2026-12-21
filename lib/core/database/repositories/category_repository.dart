import 'package:drift/drift.dart';

import '../app_database.dart';
import '../models/category_model.dart';

/// Repository interface for managing transaction categories.
abstract class CategoryRepository {
  Future<int> create(CategoryModel category);
  Future<CategoryModel?> getById(int id);
  Future<List<CategoryModel>> getAll({CategoryType? type});
  Stream<List<CategoryModel>> watchAll({CategoryType? type});
  Future<bool> update(CategoryModel category);
  Future<int> delete(int id);
}

/// Drift-backed implementation of [CategoryRepository].
class DriftCategoryRepository implements CategoryRepository {
  const DriftCategoryRepository(this._db);

  final AppDatabase _db;

  @override
  Future<int> create(CategoryModel category) {
    return _db
        .into(_db.categories)
        .insert(
          CategoriesCompanion.insert(
            name: category.name,
            type: category.type.name,
            iconName: Value(category.iconName),
            isDefault: Value(category.isDefault),
          ),
        );
  }

  @override
  Future<CategoryModel?> getById(int id) async {
    final row = await (_db.select(
      _db.categories,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  @override
  Future<List<CategoryModel>> getAll({CategoryType? type}) async {
    final query = _db.select(_db.categories)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    if (type != null) {
      query.where((t) => t.type.equals(type.name));
    }
    final rows = await query.get();
    return rows.map(_toModel).toList(growable: false);
  }

  @override
  Stream<List<CategoryModel>> watchAll({CategoryType? type}) {
    final query = _db.select(_db.categories)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    if (type != null) {
      query.where((t) => t.type.equals(type.name));
    }
    return query.watch().map(
      (rows) => rows.map(_toModel).toList(growable: false),
    );
  }

  @override
  Future<bool> update(CategoryModel category) {
    final id = category.id;
    if (id == null) {
      throw ArgumentError('Cannot update a CategoryModel without an id.');
    }
    return (_db.update(_db.categories)..where((t) => t.id.equals(id)))
        .write(
          CategoriesCompanion(
            name: Value(category.name),
            type: Value(category.type.name),
            iconName: Value(category.iconName),
            isDefault: Value(category.isDefault),
          ),
        )
        .then((count) => count > 0);
  }

  @override
  Future<int> delete(int id) {
    return (_db.delete(_db.categories)..where((t) => t.id.equals(id))).go();
  }

  CategoryModel _toModel(Category row) {
    return CategoryModel(
      id: row.id,
      name: row.name,
      type: CategoryType.fromName(row.type),
      iconName: row.iconName,
      isDefault: row.isDefault,
      createdAt: row.createdAt,
    );
  }
}
