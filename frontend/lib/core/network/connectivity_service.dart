import 'package:connectivity_plus/connectivity_plus.dart';

enum NetworkStatus { unknown, online, offline }

/// Indirection over connectivity_plus so blocs can be tested without plugins.
abstract interface class ConnectivityService {
  Future<NetworkStatus> check();

  Stream<NetworkStatus> get changes;
}

class PlatformConnectivityService implements ConnectivityService {
  PlatformConnectivityService([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  NetworkStatus _statusFor(List<ConnectivityResult> results) {
    if (results.isEmpty ||
        results.every((result) => result == ConnectivityResult.none)) {
      return NetworkStatus.offline;
    }
    return NetworkStatus.online;
  }

  @override
  Future<NetworkStatus> check() async =>
      _statusFor(await _connectivity.checkConnectivity());

  @override
  Stream<NetworkStatus> get changes =>
      _connectivity.onConnectivityChanged.map(_statusFor).distinct();
}
