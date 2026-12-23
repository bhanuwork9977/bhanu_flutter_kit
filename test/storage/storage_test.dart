import 'package:bhanu_flutter_kit/bhanu_flutter_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalStorage', () {
    late LocalStorage storage;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      storage = LocalStorage();
    });

    test('saves and retrieves primitive types', () async {
      await storage.setString('name', 'Bhanu');
      await storage.setInt('count', 10);
      await storage.setDouble('rating', 4.5);
      await storage.setBool('dark_mode', true);
      await storage.setStringList('tags', ['flutter', 'dart']);

      expect(await storage.getString('name'), equals('Bhanu'));
      expect(await storage.getInt('count'), equals(10));
      expect(await storage.getDouble('rating'), equals(4.5));
      expect(await storage.getBool('dark_mode'), isTrue);
      expect(await storage.getStringList('tags'), equals(['flutter', 'dart']));
    });

    test('checks key existence, removes key, and clears all', () async {
      await storage.setString('key1', 'value1');
      await storage.setString('key2', 'value2');

      expect(await storage.containsKey('key1'), isTrue);

      await storage.remove('key1');
      expect(await storage.containsKey('key1'), isFalse);
      expect(await storage.getString('key2'), equals('value2'));

      await storage.clear();
      expect(await storage.containsKey('key2'), isFalse);
    });
  });
}
