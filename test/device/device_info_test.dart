import 'package:bhanu_flutter_kit/bhanu_flutter_kit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppInfo', () {
    test('formats fullVersion and toMap correctly', () {
      const info = AppInfo(
        appName: 'Polystox',
        packageName: 'com.polystox.app',
        version: '1.0.4',
        buildNumber: '18',
      );

      expect(info.fullVersion, equals('1.0.4+18'));
      expect(info.toMap()['packageName'], equals('com.polystox.app'));
    });

    test('omits plus sign when buildNumber is empty', () {
      const info = AppInfo(
        appName: 'Demo',
        packageName: 'com.example.demo',
        version: '2.0.0',
        buildNumber: '',
      );

      expect(info.fullVersion, equals('2.0.0'));
    });
  });

  group('DeviceDetails', () {
    test('serializes device details via toMap', () {
      const details = DeviceDetails(
        platform: 'android',
        model: '21091116AI',
        manufacturer: 'Xiaomi',
        osVersion: '13',
        isPhysicalDevice: true,
      );

      final map = details.toMap();
      expect(map['platform'], equals('android'));
      expect(map['manufacturer'], equals('Xiaomi'));
      expect(map['isPhysicalDevice'], isTrue);
    });
  });
}
