import 'package:flutter/foundation.dart';

import '../storage/session_storage.dart';

class UserSession extends ChangeNotifier {
  final SessionStorage _storage;

  String? _userId;
  String? _accessToken;

  UserSession({SessionStorage? storage}) : _storage = storage ?? const SessionStorage();

  String? get userId => _userId;
  String? get accessToken => _accessToken;

  bool get isAuthenticated => _userId != null && _accessToken != null;

  Future<void> init() async {
    final (userId, accessToken) = await _storage.readSession();
    _userId = userId;
    _accessToken = accessToken;
    notifyListeners();
  }

  Future<void> setAuth({required String userId, required String accessToken}) async {
    _userId = userId;
    _accessToken = accessToken;
    await _storage.writeSession(userId: userId, accessToken: accessToken);
    notifyListeners();
  }

  Future<void> clear() async {
    _userId = null;
    _accessToken = null;
    await _storage.clearSession();
    notifyListeners();
  }
}
