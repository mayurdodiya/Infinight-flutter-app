import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the login token + the last known profile so the app can start
/// signed-in. Call [Session.load] once before `runApp`.
class Session {
  Session._();

  static const _tokenKey = 'infinight_token';
  static const _userKey = 'infinight_user';

  static String? token;
  static Map<String, dynamic>? user;

  /// Bumps whenever the signed-in user's data changes, so screens showing it (Home header) can refresh.
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  static bool get isLoggedIn => token != null && token!.isNotEmpty;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString(_tokenKey);
    final raw = prefs.getString(_userKey);
    if (raw != null) {
      try {
        user = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {
        user = null;
      }
    }
  }

  static Future<void> save(String newToken, Map<String, dynamic> newUser) async {
    token = newToken;
    user = newUser;
    changes.value++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, newToken);
    await prefs.setString(_userKey, jsonEncode(newUser));
  }

  static Future<void> updateUser(Map<String, dynamic> newUser) async {
    user = newUser;
    changes.value++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(newUser));
  }

  static Future<void> clear() async {
    token = null;
    user = null;
    changes.value++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}
