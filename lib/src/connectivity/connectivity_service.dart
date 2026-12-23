import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Simplified network connection status across platforms.
enum NetworkStatus { wifi, mobile, ethernet, vpn, bluetooth, other, none }

/// Service for checking and monitoring device network connectivity.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  /// Maps a list of [ConnectivityResult] values into a single [NetworkStatus].
  static NetworkStatus mapResults(List<ConnectivityResult> results) {
    if (results.isEmpty || results.every((r) => r == ConnectivityResult.none)) {
      return NetworkStatus.none;
    }
    if (results.contains(ConnectivityResult.wifi)) return NetworkStatus.wifi;
    if (results.contains(ConnectivityResult.ethernet)) {
      return NetworkStatus.ethernet;
    }
    if (results.contains(ConnectivityResult.mobile)) {
      return NetworkStatus.mobile;
    }
    if (results.contains(ConnectivityResult.vpn)) return NetworkStatus.vpn;
    if (results.contains(ConnectivityResult.bluetooth)) {
      return NetworkStatus.bluetooth;
    }
    return NetworkStatus.other;
  }

  /// Returns the current [NetworkStatus].
  Future<NetworkStatus> getCurrentStatus() async {
    final results = await _connectivity.checkConnectivity();
    return mapResults(results);
  }

  /// Returns `true` if the device has any active network interface.
  Future<bool> isConnected() async {
    final status = await getCurrentStatus();
    return status != NetworkStatus.none;
  }

  /// Stream emitting [NetworkStatus] whenever connectivity changes.
  Stream<NetworkStatus> get onStatusChanged =>
      _connectivity.onConnectivityChanged.map(mapResults).distinct();

  /// Stream emitting `true` (connected) or `false` (offline) on changes.
  Stream<bool> get onConnectionChanged =>
      onStatusChanged.map((status) => status != NetworkStatus.none).distinct();
}
