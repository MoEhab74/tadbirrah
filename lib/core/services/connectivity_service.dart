import 'package:connectivity_plus/connectivity_plus.dart';

/// Reusable wrapper around [Connectivity] to check internet availability
/// before making remote requests anywhere in the app.
class ConnectivityService {
  final Connectivity _connectivity;

  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  /// Returns `true` if the device has an active network connection
  /// (Wi-Fi, mobile data, ethernet, etc.).
  Future<bool> get isConnected async {
    final results = await _connectivity.checkConnectivity();
    return _hasConnection(results);
  }

  /// Emits `true` when connectivity is restored and `false` when offline.
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged
        .map(_hasConnection)
        .distinct();
  }

  bool _hasConnection(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }
}
