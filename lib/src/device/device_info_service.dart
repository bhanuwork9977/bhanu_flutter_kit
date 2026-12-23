import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

/// Immutable snapshot of basic device metadata across platforms.
class DeviceDetails {
  const DeviceDetails({
    required this.platform,
    required this.model,
    required this.manufacturer,
    required this.osVersion,
    required this.isPhysicalDevice,
  });

  final String platform;
  final String model;
  final String manufacturer;
  final String osVersion;
  final bool isPhysicalDevice;

  /// Converts device details into a map suitable for API headers or logs.
  Map<String, dynamic> toMap() => {
    'platform': platform,
    'model': model,
    'manufacturer': manufacturer,
    'osVersion': osVersion,
    'isPhysicalDevice': isPhysicalDevice,
  };
}

/// Service for retrieving safe, cross-platform device metadata.
class DeviceInfoService {
  DeviceInfoService({DeviceInfoPlugin? plugin})
    : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;
  DeviceDetails? _cached;

  /// Fetches [DeviceDetails] for the current platform and caches it.
  Future<DeviceDetails> getDeviceDetails({bool forceRefresh = false}) async {
    if (_cached != null && !forceRefresh) return _cached!;

    if (kIsWeb) {
      final web = await _plugin.webBrowserInfo;
      _cached = DeviceDetails(
        platform: 'web',
        model: web.browserName.name,
        manufacturer: web.vendor ?? 'unknown',
        osVersion: web.platform ?? 'unknown',
        isPhysicalDevice: true,
      );
      return _cached!;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final android = await _plugin.androidInfo;
        _cached = DeviceDetails(
          platform: 'android',
          model: android.model,
          manufacturer: android.manufacturer,
          osVersion: android.version.release,
          isPhysicalDevice: android.isPhysicalDevice,
        );
      case TargetPlatform.iOS:
        final ios = await _plugin.iosInfo;
        _cached = DeviceDetails(
          platform: 'ios',
          model: ios.utsname.machine,
          manufacturer: 'Apple',
          osVersion: ios.systemVersion,
          isPhysicalDevice: ios.isPhysicalDevice,
        );
      case TargetPlatform.macOS:
        final mac = await _plugin.macOsInfo;
        _cached = DeviceDetails(
          platform: 'macos',
          model: mac.model,
          manufacturer: 'Apple',
          osVersion: mac.osRelease,
          isPhysicalDevice: true,
        );
      case TargetPlatform.windows:
        final win = await _plugin.windowsInfo;
        _cached = DeviceDetails(
          platform: 'windows',
          model: win.productName,
          manufacturer: 'Microsoft',
          osVersion: win.displayVersion,
          isPhysicalDevice: true,
        );
      case TargetPlatform.linux:
        final linux = await _plugin.linuxInfo;
        _cached = DeviceDetails(
          platform: 'linux',
          model: linux.prettyName,
          manufacturer: linux.id,
          osVersion: linux.version ?? 'unknown',
          isPhysicalDevice: true,
        );
      case TargetPlatform.fuchsia:
        _cached = const DeviceDetails(
          platform: 'fuchsia',
          model: 'unknown',
          manufacturer: 'unknown',
          osVersion: 'unknown',
          isPhysicalDevice: true,
        );
    }

    return _cached!;
  }
}
