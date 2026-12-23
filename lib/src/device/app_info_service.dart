import 'package:package_info_plus/package_info_plus.dart';

/// Immutable snapshot of application metadata.
class AppInfo {
  const AppInfo({
    required this.appName,
    required this.packageName,
    required this.version,
    required this.buildNumber,
  });

  final String appName;
  final String packageName;
  final String version;
  final String buildNumber;

  /// Returns version combined with build number (e.g. `1.0.4+18`).
  String get fullVersion =>
      buildNumber.isEmpty ? version : '$version+$buildNumber';

  /// Converts app metadata into a map suitable for API headers or crash logs.
  Map<String, String> toMap() => {
    'appName': appName,
    'packageName': packageName,
    'version': version,
    'buildNumber': buildNumber,
    'fullVersion': fullVersion,
  };
}

/// Service for reading application version and package metadata.
class AppInfoService {
  AppInfoService();

  AppInfo? _cached;

  /// Fetches [AppInfo] from the platform and caches it in memory.
  Future<AppInfo> getAppInfo({bool forceRefresh = false}) async {
    if (_cached != null && !forceRefresh) return _cached!;

    final info = await PackageInfo.fromPlatform();
    _cached = AppInfo(
      appName: info.appName,
      packageName: info.packageName,
      version: info.version,
      buildNumber: info.buildNumber,
    );
    return _cached!;
  }
}
