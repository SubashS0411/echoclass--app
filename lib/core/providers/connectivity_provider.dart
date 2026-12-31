import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class ConnectivityChecker {
  Future<bool> hasConnection();
}

class PluginConnectivityChecker implements ConnectivityChecker {
  PluginConnectivityChecker([Connectivity? connectivity])
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> hasConnection() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }
}

final connectivityCheckerProvider = Provider<ConnectivityChecker>((ref) {
  return PluginConnectivityChecker();
});
