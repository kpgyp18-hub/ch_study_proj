import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionStorage {
  static const _keyUserId = 'session_user_id';
  static const _keyAccessToken = 'session_access_token';

  final FlutterSecureStorage _storage;

  const SessionStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<(String?, String?)> readSession() async {
    try {
      final userId = await _storage.read(key: _keyUserId);
      final accessToken = await _storage.read(key: _keyAccessToken);
      return (userId, accessToken);
    } on MissingPluginException {
      return (null, null);
    }
  }

  Future<void> writeSession({required String userId, required String accessToken}) async {
    try {
      await _storage.write(key: _keyUserId, value: userId);
      await _storage.write(key: _keyAccessToken, value: accessToken);
    } on MissingPluginException {
      return;
    }
  }

  Future<void> clearSession() async {
    try {
      await _storage.delete(key: _keyUserId);
      await _storage.delete(key: _keyAccessToken);
    } on MissingPluginException {
      return;
    }
  }
}
