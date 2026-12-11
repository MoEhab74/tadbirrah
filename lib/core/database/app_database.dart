import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

// The name of the generated part file for the Drift database.
// This file defines the local database schema and operations for caching ingredients and pantry items.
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
  DateTimeColumn get expiryDate => dateTime().nullable()();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();
  
  // These fields why??
  TextColumn get ingredientNameAr => text().nullable()();
  TextColumn get ingredientCategory => text().nullable()();
  RealColumn get ingredientAvgPricePerUnit =>
      real().withDefault(const Constant(0.0))();

  // Define the primary key for the table
  @override
  Set<Column> get primaryKey => {id};
}

/// Outbox table storing offline mutations until internet is restored.
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get targetTable => text()();
  TextColumn get operation => text()(); // 'upsert' | 'delete'
  TextColumn get recordId => text()();
  TextColumn get payload => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// Cached favorites table for storing favorite recipes locally for offline access.
class CachedFavorites extends Table {
  TextColumn get recipeId => text()();
  TextColumn get recipeJson => text()(); // JSON الكامل بتاع الوصفة بمقاديرها
  DateTimeColumn get savedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {recipeId};
}

// Cached household profile for offline-first access (name, budget, family size, preferences).
class CachedHouseholds extends Table {
  TextColumn get id => text()();
  TextColumn get householdJson => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// DAO (Data Access Object) for the local database,
// providing methods to interact with cached ingredients, pantry items, and sync queue.
@DriftDatabase(
  tables: [
    CachedIngredients,
    CachedPantryItems,
    SyncQueue,
    CachedFavorites,
    CachedHouseholds,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(cachedPantryItems);
          }
          if (from < 3) {
            await m.createTable(syncQueue);
          }
          if (from < 4) {
            await m.createTable(cachedFavorites);
          }
          if (from < 5) {
            await m.addColumn(cachedPantryItems, cachedPantryItems.expiryDate);
          }
          if (from < 6) {
            await m.createTable(cachedHouseholds);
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

  // Get a single cached pantry item by ID (used for offline updates).
  Future<CachedPantryItem?> getCachedPantryItemById(String id) {
    return (select(cachedPantryItems)..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
  }

  // Get a single cached ingredient by ID (used for offline pantry additions).
  Future<CachedIngredient?> getCachedIngredientById(String id) {
    return (select(cachedIngredients)..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
  }

  // ==========================================
  // SyncQueue (Outbox) operations
  // ==========================================

  Future<void> enqueueSync({
    required String tableName,
    required String operation,
    required String recordId,
    String? payload,
  }) async {
    await into(syncQueue).insert(
      SyncQueueCompanion.insert(
        targetTable: tableName,
        operation: operation,
        recordId: recordId,
        payload: Value(payload),
      ),
    );
  }

  Future<List<SyncQueueData>> getPendingSyncItems() {
    return (select(syncQueue)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
  }

  Future<void> deleteSyncItem(int id) async {
    await (delete(syncQueue)..where((t) => t.id.equals(id))).go();
  }

  Future<bool> hasPendingSyncForTable(String table) async {
    final rows = await (select(syncQueue)
          ..where((t) => t.targetTable.equals(table))
          ..limit(1))
        .get();
    return rows.isNotEmpty;
  }

    // ==========================================
  // CachedFavorites operations
  // ==========================================

  Future<List<CachedFavorite>> getAllCachedFavorites() {
    return (select(cachedFavorites)
          ..orderBy([(t) => OrderingTerm.desc(t.savedAt)]))
        .get();
  }

  Future<void> replaceAllFavorites(
    List<CachedFavoritesCompanion> items,
  ) async {
    await transaction(() async {
      await delete(cachedFavorites).go();
      await batch((b) {
        b.insertAllOnConflictUpdate(cachedFavorites, items);
      });
    });
  }

  Future<void> upsertCachedFavorite(CachedFavoritesCompanion item) async {
    await into(cachedFavorites).insertOnConflictUpdate(item);
  }

  Future<void> deleteCachedFavorite(String recipeId) async {
    await (delete(cachedFavorites)..where((t) => t.recipeId.equals(recipeId)))
        .go();
  }

  // ==========================================
  // CachedHouseholds operations
  // ==========================================

  Future<CachedHousehold?> getCachedHousehold(String id) {
    return (select(cachedHouseholds)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> upsertCachedHousehold(CachedHouseholdsCompanion item) async {
    await into(cachedHouseholds).insertOnConflictUpdate(item);
  }

  Future<void> deletePendingSyncForRecord({
    required String tableName,
    required String recordId,
  }) async {
    await (delete(syncQueue)
          ..where((t) =>
              t.targetTable.equals(tableName) & t.recordId.equals(recordId)))
        .go();
  }

  /// Clears all user-specific cached tables on logout while keeping the shared
  /// `cachedIngredients` catalog intact.
  Future<void> clearUserCache() async {
    await transaction(() async {
      await delete(cachedPantryItems).go();
      await delete(cachedFavorites).go();
      await delete(cachedHouseholds).go();
      await delete(syncQueue).go();
    });
  }
}
