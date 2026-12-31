import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class ConnectivityChecker {
  Future<bool> hasConnection();
  Stream<bool> watchConnection();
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

  @override
  Stream<bool> watchConnection() async* {
    yield await hasConnection();
    yield* _connectivity.onConnectivityChanged.map(
      (results) => results.any((r) => r != ConnectivityResult.none),
    );
  }
}

final connectivityCheckerProvider = Provider<ConnectivityChecker>((ref) {
  return PluginConnectivityChecker();
});

final isOnlineStreamProvider = StreamProvider<bool>((ref) {
  return ref.watch(connectivityCheckerProvider).watchConnection();
});
