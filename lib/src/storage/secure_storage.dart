import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted key-value storage wrapper around [FlutterSecureStorage].
///
/// Recommended for sensitive values such as access tokens, refresh tokens,
/// session IDs, and API secrets.
class SecureStorage {
  SecureStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  /// Default keys used by token convenience helpers.
  static const String accessTokenKey = 'bfk_access_token';
  static const String refreshTokenKey = 'bfk_refresh_token';

  /// Write a key-value pair to secure storage.
  Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  /// Read a value by [key] from secure storage.
  Future<String?> read(String key) async {
    return _storage.read(key: key);
  }

  /// Check whether [key] exists in secure storage.
  Future<bool> containsKey(String key) async {
    return _storage.containsKey(key: key);
  }

  /// Delete a single value by [key].
  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  /// Delete all values from secure storage.
  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }

  /// Save the auth access token.
  Future<void> saveAccessToken(String token) async {
    await write(accessTokenKey, token);
  }

  /// Retrieve the auth access token.
  Future<String?> getAccessToken() async {
    return read(accessTokenKey);
  }

  /// Save the auth refresh token.
  Future<void> saveRefreshToken(String token) async {
    await write(refreshTokenKey, token);
  }

  /// Retrieve the auth refresh token.
  Future<String?> getRefreshToken() async {
    return read(refreshTokenKey);
  }

  /// Remove both access and refresh tokens (useful on logout).
  Future<void> clearTokens() async {
    await delete(accessTokenKey);
    await delete(refreshTokenKey);
  }
}
