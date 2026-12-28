import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config.dart';
import 'session.dart';

export 'session.dart' show J;

class ApiException implements Exception {
  final String message;
  final int? status;
  ApiException(this.message, [this.status]);
  @override
  String toString() => message;
}

List<J> asList(dynamic v) =>
    v is List ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : <J>[];

J asMap(dynamic v) => v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

/// Every call here maps 1:1 to an endpoint the website already uses.
class Api {
  static Future<J> _req(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
    bool auth = true,
    String fallback = 'Something went wrong. Please try again.',
  }) async {
    var uri = Uri.parse('$kApiBase$path');
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(queryParameters: query);
    }
    final req = http.Request(method, uri);
    req.headers['Content-Type'] = 'application/json';
    if (auth && Session.token != null) {
      req.headers['Authorization'] = 'Bearer ${Session.token}';
    }
    if (body != null) req.body = jsonEncode(body);

    http.Response res;
    try {
      final streamed = await req.send().timeout(const Duration(seconds: 40));
      res = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw ApiException('Server is taking too long. Please try again.');
    } catch (_) {
      throw ApiException('Network error. Check your internet connection.');
    }

    J data = {};
    try {
      final d = jsonDecode(res.body);
      if (d is Map) data = Map<String, dynamic>.from(d);
    } catch (_) {}

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException((data['message'] ?? fallback).toString(), res.statusCode);
    }
    return data;
  }

  // ---------- AUTH ----------
  static Future<J> register(String username, String email, String password) =>
      _req('POST', '/auth/register',
          body: {'username': username, 'email': email, 'password': password}, auth: false);

  static Future<J> login(String email, String password) =>
      _req('POST', '/auth/login', body: {'email': email, 'password': password}, auth: false);

  static Future<J> me() => _req('GET', '/auth/me');

  // ---------- PLAYER PROFILE ----------
  static Future<J> players(Map<String, String> q) => _req('GET', '/player-profile', query: q, auth: false);
  static Future<J> myProfile() => _req('GET', '/player-profile/me');
  static Future<J> saveProfile(J payload, {required bool exists}) =>
      _req(exists ? 'PUT' : 'POST', '/player-profile', body: payload);

  // ---------- SQUADS ----------
  static Future<J> squads(Map<String, String> q) => _req('GET', '/squads', query: q, auth: false);
  static Future<J> mySquads() => _req('GET', '/squads/my-squads');
  static Future<J> createSquad(J payload) => _req('POST', '/squads', body: payload);
  static Future<J> updateSquad(String id, J payload) => _req('PATCH', '/squads/$id', body: payload);
  static Future<J> deleteSquad(String id) => _req('DELETE', '/squads/$id');
  static Future<J> leaveSquad(String id) => _req('DELETE', '/squads/$id/leave');
  static Future<J> removeMember(String id, String memberId) =>
      _req('DELETE', '/squads/$id/members/$memberId');
  static Future<J> assignIGL(String id, String memberId) =>
      _req('PATCH', '/squads/$id/igl', body: {'memberId': memberId});
  static Future<J> requestJoin(String id, {String message = ''}) =>
      _req('POST', '/squads/$id/join-requests', body: {'message': message});
  static Future<J> joinRequests(String id) => _req('GET', '/squads/$id/join-requests');
  static Future<J> reviewJoinRequest(String id, String requestId, String action) =>
      _req('PATCH', '/squads/$id/join-requests/$requestId', body: {'action': action});

  // ---------- SCRIMS ----------
  static Future<J> scrims(Map<String, String> q) => _req('GET', '/scrims', query: q, auth: false);
  static Future<J> scrim(String id) => _req('GET', '/scrims/$id', auth: false);
  static Future<J> createScrim(J payload) => _req('POST', '/scrims', body: payload);
  static Future<J> updateScrim(String id, J payload) => _req('PATCH', '/scrims/$id', body: payload);
  static Future<J> deleteScrim(String id) => _req('DELETE', '/scrims/$id');
  static Future<J> updateScrimStatus(String id, String status) =>
      _req('PATCH', '/scrims/$id/status', body: {'status': status});
  static Future<J> registerForScrim(String id, J payload) =>
      _req('POST', '/scrims/$id/register', body: payload);
  static Future<J> cancelRegistration(String id, String regId) =>
      _req('DELETE', '/scrims/$id/registrations/$regId');
  static Future<J> scrimRegistrations(String id) => _req('GET', '/scrims/$id/registrations');
  static Future<J> reviewRegistration(String id, String regId, String action) =>
      _req('PATCH', '/scrims/$id/registrations/$regId', body: {'action': action});
  static Future<J> myRegistrations() => _req('GET', '/scrims/my/registrations');
  static Future<J> leaderboard(String id) => _req('GET', '/scrims/$id/leaderboard', auth: false);
  static Future<J> saveResults(String id, List<J> results) =>
      _req('PUT', '/scrims/$id/results', body: {'results': results});
  static Future<J> setRoomCredentials(String id, String roomId, String roomPassword) =>
      _req('PUT', '/scrims/$id/room-credentials',
          body: {'roomId': roomId, 'roomPassword': roomPassword});
  static Future<J> getRoomCredentials(String id) => _req('GET', '/scrims/$id/room-credentials');
  static Future<J> assignSlot(String id, String regId, int slot) =>
      _req('PATCH', '/scrims/$id/registrations/$regId/slot', body: {'slotNumber': slot});
}