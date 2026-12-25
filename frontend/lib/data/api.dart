import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'models.dart';

/// Override with: flutter run --dart-define=API_URL=http://192.168.1.20:8000
const _envUrl = String.fromEnvironment('API_URL');

String get apiBaseUrl {
  if (_envUrl.isNotEmpty) return _envUrl;
  // The Android emulator reaches the host machine through 10.0.2.2.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000';
  }
  return 'http://127.0.0.1:8000';
}

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ApiClient {
  final _http = http.Client();

  String? token;
  void Function()? onUnauthorized;

  void close() => _http.close();

  Uri _uri(String path) => Uri.parse('$apiBaseUrl$path');

  Future<dynamic> _send(http.BaseRequest request) async {
    final sentToken = token;
    if (sentToken != null) {
      request.headers['Authorization'] = 'Bearer $sentToken';
    }
    final http.Response res;
    try {
      final streamed = await _http
          .send(request)
          .timeout(const Duration(seconds: 90));
      res = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 90));
    } on TimeoutException {
      throw ApiException('The server took too long to answer.');
    } catch (_) {
      throw ApiException('Cannot reach the server at $apiBaseUrl.');
    }
    final body = res.bodyBytes.isEmpty ? null : _decode(res.bodyBytes);
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    if (res.statusCode == 401 && sentToken != null && sentToken == token) {
      onUnauthorized?.call();
    }
    final detail = body is Map ? body['detail'] : null;
    throw ApiException(
      detail is String ? detail : 'Server error (${res.statusCode}).',
    );
  }

  dynamic _decode(Uint8List bytes) {
    try {
      return jsonDecode(utf8.decode(bytes));
    } on FormatException {
      return null;
    }
  }

  Future<dynamic> _get(String path) => _send(http.Request('GET', _uri(path)));

  Future<dynamic> _post(String path, Map<String, dynamic> body) => _send(
    http.Request('POST', _uri(path))
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode(body),
  );

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String role,
  ) async => await _post('/auth/register', {
    'name': name,
    'email': email,
    'password': password,
    'role': role,
  }) as Map<String, dynamic>;

  Future<Map<String, dynamic>> login(String email, String password) async =>
      await _post('/auth/login', {'email': email, 'password': password})
          as Map<String, dynamic>;

  Future<Map<String, dynamic>> me() async =>
      await _get('/auth/me') as Map<String, dynamic>;

  Future<void> logout() async {
    await _send(http.Request('POST', _uri('/auth/logout')));
  }

  Future<List<AppNotification>> notifications() async => [
    for (final j in await _get('/api/notifications') as List)
      AppNotification.fromJson(j),
  ];

  Future<void> markRead(String id) async {
    await _send(http.Request('POST', _uri('/api/notifications/$id/read')));
  }

  Future<void> markAllRead() async {
    await _send(http.Request('POST', _uri('/api/notifications/read-all')));
  }

  Future<List<String>> progress(String matchId) async =>
      List<String>.from(await _get('/api/matches/$matchId/progress') as List);

  Future<void> setProgress(String matchId, String item, bool done) async {
    await _send(
      http.Request('PUT', _uri('/api/matches/$matchId/progress'))
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode({'item': item, 'done': done}),
    );
  }

  Future<List<Applicant>> applicants(String offerId) async => [
    for (final j in await _get('/api/offers/$offerId/applications') as List)
      Applicant.fromJson(j),
  ];

  Future<void> setStatus(String matchId, String status) async {
    await _send(
      http.Request('PATCH', _uri('/api/matches/$matchId/status'))
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode({'status': status}),
    );
  }

  Future<List<JobOffer>> offers() async => [
    for (final j in await _get('/api/offers') as List) JobOffer.fromJson(j),
  ];

  Future<JobOffer> createOffer({
    required String title,
    required String company,
    required String location,
    required String contract,
    required bool remote,
    required String description,
  }) async => JobOffer.fromJson(
    await _post('/api/offers', {
      'title': title,
      'company': company,
      'location': location,
      'contract': contract,
      'remote': remote,
      'description': description,
    }),
  );

  Future<List<CvFile>> cvs() async => [
    for (final j in await _get('/api/cvs') as List) CvFile.fromJson(j),
  ];

  Future<CvFile> uploadCv(String name, Uint8List bytes) async {
    final request = http.MultipartRequest('POST', _uri('/api/cvs'))
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: name));
    return CvFile.fromJson(await _send(request));
  }

  Future<Map<String, MatchData>> previews(String cvId) async {
    final json = await _get('/api/cvs/$cvId/previews') as Map<String, dynamic>;
    return {for (final e in json.entries) e.key: MatchData.fromJson(e.value)};
  }

  Future<List<HistoryEntry>> history() async => [
    for (final j in await _get('/api/matches') as List)
      HistoryEntry.fromJson(j),
  ];

  Future<HistoryEntry> createMatch({
    required String cvId,
    String? offerId,
    String title = '',
    String company = '',
    String description = '',
    bool apply = false,
    String message = '',
  }) async => HistoryEntry.fromJson(
    await _post('/api/matches', {
      'cv_id': cvId,
      'offer_id': offerId,
      'title': title,
      'company': company,
      'description': description,
      'apply': apply,
      'message': message,
    }),
  );
}

final apiProvider = Provider<ApiClient>((ref) {
  final client = ApiClient();
  ref.onDispose(client.close);
  return client;
});
