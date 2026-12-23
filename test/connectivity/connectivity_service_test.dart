import 'package:bhanu_flutter_kit/bhanu_flutter_kit.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ConnectivityService.mapResults', () {
    test('returns none for empty list or only ConnectivityResult.none', () {
      expect(ConnectivityService.mapResults([]), equals(NetworkStatus.none));
      expect(
        ConnectivityService.mapResults([ConnectivityResult.none]),
        equals(NetworkStatus.none),
      );
    });

    test('prioritizes wifi, then ethernet, then mobile', () {
      expect(
        ConnectivityService.mapResults([
          ConnectivityResult.mobile,
          ConnectivityResult.wifi,
        ]),
        equals(NetworkStatus.wifi),
      );
      expect(
        ConnectivityService.mapResults([
          ConnectivityResult.mobile,
          ConnectivityResult.ethernet,
        ]),
        equals(NetworkStatus.ethernet),
      );
      expect(
        ConnectivityService.mapResults([ConnectivityResult.mobile]),
        equals(NetworkStatus.mobile),
      );
    });

    test('maps vpn, bluetooth, and other results', () {
      expect(
        ConnectivityService.mapResults([ConnectivityResult.vpn]),
        equals(NetworkStatus.vpn),
      );
      expect(
        ConnectivityService.mapResults([ConnectivityResult.bluetooth]),
        equals(NetworkStatus.bluetooth),
      );
      expect(
        ConnectivityService.mapResults([ConnectivityResult.other]),
        equals(NetworkStatus.other),
      );
    });
  });
}
