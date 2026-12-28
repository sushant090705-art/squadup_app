import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef J = Map<String, dynamic>;

/// Same data the website keeps in localStorage: squadup_token / squadup_user.
class Session {
  static String? token;
  static J user = {};
  static final ValueNotifier<bool> loggedIn = ValueNotifier<bool>(false);

  static String? get userId {
    final id = user['_id'] ?? user['id'];
    return id?.toString();
  }

  static String get username => (user['username'] ?? 'Player').toString();

  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    token = p.getString('squadup_token');
    final raw = p.getString('squadup_user');
    if (raw != null) {
      try {
        final d = jsonDecode(raw);
        if (d is Map<String, dynamic>) user = d;
      } catch (_) {}
    }
    loggedIn.value = token != null && token!.isNotEmpty;
  }

  static Future<void> save(String t, J? u) async {
    final p = await SharedPreferences.getInstance();
    token = t;
    await p.setString('squadup_token', t);
    if (u != null) {
      user = u;
      await p.setString('squadup_user', jsonEncode(u));
    }
    loggedIn.value = true;
  }

  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    token = null;
    user = {};
    await p.remove('squadup_token');
    await p.remove('squadup_user');
    loggedIn.value = false;
  }
}