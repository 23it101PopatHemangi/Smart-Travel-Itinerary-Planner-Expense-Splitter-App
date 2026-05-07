import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'storage_service.dart';

/// Mock Firebase sync service.
/// Simulates online/offline sync behavior without actual Firebase.
class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _isOnline = false;
  bool _isSyncing = false;

  Stream<bool> get onlineStream => _connectivity.onConnectivityChanged.map(
        (results) => !results.contains(ConnectivityResult.none),
      );

  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;

  Future<void> initialize() async {
    final results = await _connectivity.checkConnectivity();
    _isOnline = !results.contains(ConnectivityResult.none);

    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (results) {
        final wasOffline = !_isOnline;
        _isOnline = !results.contains(ConnectivityResult.none);
        if (wasOffline && _isOnline) {
          // Auto-sync when reconnected
          syncPendingData();
        }
      },
    );
  }

  /// Simulate syncing unsynced data to "Firebase"
  Future<SyncResult> syncPendingData() async {
    if (!_isOnline || _isSyncing) {
      return SyncResult(success: false, message: 'Offline or already syncing');
    }

    _isSyncing = true;
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 2));

      final unsyncedTrips = StorageService.getUnsyncedTrips();
      final unsyncedExpenses = StorageService.getUnsyncedExpenses();

      // Mock sync: mark everything as synced
      for (final trip in unsyncedTrips) {
        await StorageService.markTripSynced(trip.id);
      }

      _isSyncing = false;
      return SyncResult(
        success: true,
        message: 'Synced ${unsyncedTrips.length} trips, '
            '${unsyncedExpenses.length} expenses',
        syncedCount: unsyncedTrips.length + unsyncedExpenses.length,
      );
    } catch (e) {
      _isSyncing = false;
      return SyncResult(success: false, message: 'Sync failed: $e');
    }
  }

  Future<void> dispose() async {
    await _connectivitySubscription?.cancel();
  }
}

class SyncResult {
  final bool success;
  final String message;
  final int syncedCount;

  const SyncResult({
    required this.success,
    required this.message,
    this.syncedCount = 0,
  });
}
