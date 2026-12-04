import 'dart:async';
import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/database/app_database.dart';
import 'package:tadbirrah/core/services/connectivity_service.dart';

/// Background synchronization engine (Outbox / Sync Queue pattern).
/// Watches connectivity and pushes queued offline mutations to Supabase in order.
class SyncService {
  final AppDatabase appDatabase;
  final SupabaseClient supabaseClient;
  final ConnectivityService connectivityService;

  StreamSubscription<bool>? _connectivitySub;
  bool _isSyncing = false;

  SyncService({
    required this.appDatabase,
    required this.supabaseClient,
    required this.connectivityService,
  });

  /// Call once after Supabase.initialize() in main.dart.
  void startListening() {
    _connectivitySub?.cancel();
    _connectivitySub =
        connectivityService.onConnectivityChanged.listen((isOnline) {
      if (isOnline) {
        syncPendingChanges();
      }
    });

    // Also attempt an initial sync on startup if online
    syncPendingChanges();
  }

  /// Pushes all pending rows in [SyncQueue] to Supabase in FIFO order.
  Future<void> syncPendingChanges() async {
    if (_isSyncing) return;
    if (supabaseClient.auth.currentUser == null) return;
    if (!await connectivityService.isConnected) return;

    _isSyncing = true;
    try {
      final pending = await appDatabase.getPendingSyncItems();
      for (final item in pending) {
        try {
          if (item.operation == 'upsert' && item.payload != null) {
            final data = jsonDecode(item.payload!) as Map<String, dynamic>;
            await supabaseClient.from(item.targetTable).upsert(data);
          } else if (item.operation == 'delete') {
            if (item.targetTable == 'favorites') {
              final userId = supabaseClient.auth.currentUser!.id;
              await supabaseClient
                  .from('favorites')
                  .delete()
                  .eq('household_id', userId)
                  .eq('recipe_id', item.recordId);
            } else {
              await supabaseClient
                  .from(item.targetTable)
                  .delete()
                  .eq('id', item.recordId);
            }
          }

          // Remove from queue only after Supabase confirms success
          await appDatabase.deleteSyncItem(item.id);
        } catch (_) {
          // Stop if network drops mid-sync; remaining items retry next time
          break;
        }
      }
    } finally {
      _isSyncing = false;
    }
  }

  void dispose() {
    _connectivitySub?.cancel();
  }
}
