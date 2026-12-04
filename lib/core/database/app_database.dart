import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// A local cache table for ingredients fetched from Supabase.
// This table is used to store ingredient data locally for offline access and faster retrieval.
class CachedIngredients extends Table {
  TextColumn get id => text()();
  TextColumn get nameAr => text()();
  TextColumn get category => text()();
  TextColumn get defaultUnit => text()();
  RealColumn get avgPricePerUnit => real().withDefault(const Constant(0.0))();

  // Define the primary key for the table from Supabase
  @override
  Set<Column> get primaryKey => {id};
}

class CachedPantryItems extends Table {
  TextColumn get id => text()();
  TextColumn get householdId => text()();
  TextColumn get ingredientId => text()();
  TextColumn get customName => text().nullable()();
  RealColumn get quantity => real()();
  TextColumn get unit => text()();
  TextColumn get storageLocation => text()();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  TextColumn get ingredientNameAr => text().nullable()();
  TextColumn get ingredientCategory => text().nullable()();
  RealColumn get ingredientAvgPricePerUnit =>
      real().withDefault(const Constant(0.0))();

  // Define the primary key for the table
  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [CachedIngredients, CachedPantryItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(cachedPantryItems);
          }
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'tadbirrah_db');
  }

  // Get all cached ingredients from the local database, ordered by name in Arabic.
  Future<List<CachedIngredient>> getAllCachedIngredients() {
    return (select(cachedIngredients)
          ..orderBy([(t) => OrderingTerm.asc(t.nameAr)]))
        .get();
  }

  // Save a list of ingredients to the local database. If an ingredient already exists, it will be updated.
  Future<void> saveIngredients(List<CachedIngredientsCompanion> items) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(cachedIngredients, items);
    });
  }

  // CachedPantryItems CRUD operations

  // Get all cached pantry items from the local database,
  // ordered by the date they were added (most recent first).
  Future<List<CachedPantryItem>> getAllCachedPantryItems() {
    return (select(cachedPantryItems)
          ..orderBy([(t) => OrderingTerm.desc(t.addedAt)]))
        .get();
  }

  // Replace all cached pantry items in the local database with a new list of items.
  Future<void> replacePantryItems(
      List<CachedPantryItemsCompanion> items) async {
    await transaction(() async {
      await delete(cachedPantryItems).go();
      await batch((batch) {
        batch.insertAll(cachedPantryItems, items);
      });
    });
  }

  // Add or Update a single pantry item in the local database.
  //If the item already exists, it will be updated.
  Future<void> addOrUpdatePantryItem(CachedPantryItemsCompanion item) async {
    await into(cachedPantryItems).insertOnConflictUpdate(item);
  }

  // Delete a pantry item from the local database by its ID.
  Future<void> deletePantryItem(String id) async {
    await (delete(cachedPantryItems)..where((tbl) => tbl.id.equals(id))).go();
  }
}
