import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  final _logger = Logger('WatchAuth');

  String? token;
  String? serverUrl;
  late http.Client client;

  AuthProvider() {
    client = http.Client();
    _load();
  }

  bool get isAuth => token != null && serverUrl != null;

  String getAppNameHeader() => 'intambwere-watch';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    serverUrl = prefs.getString('serverUrl');
    token = prefs.getString('token');
    notifyListeners();
  }

  Future<void> logout() async {
    token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }

  Future<void> save(String serverUrl, String token) async {
    this.serverUrl = _normalize(serverUrl);
    this.token = token.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('serverUrl', this.serverUrl!);
    await prefs.setString('token', this.token!);
    notifyListeners();
  }

  String _normalize(String url) => url.trim().replaceAll(RegExp(r'/+$'), '');

  Uri _uri(String base, String path) => Uri.parse('${_normalize(base)}/api/v2/$path/');

  Future<bool> testToken(String serverUrl, String token) async {
    final url = _uri(serverUrl, 'userprofile');
    final response = await client.get(url, headers: {
      HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
      HttpHeaders.userAgentHeader: getAppNameHeader(),
      HttpHeaders.authorizationHeader: 'Token ${token.trim()}',
    });
    _logger.fine('Token test status: ${response.statusCode}');
    return response.statusCode == 200;
  }

  Future<void> loginWithPassword({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    final resp = await client.post(
      _uri(serverUrl, 'login'),
      headers: {
        HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
        HttpHeaders.userAgentHeader: getAppNameHeader(),
      },
      body: json.encode({'username': username, 'password': password}),
    );
    if (resp.statusCode >= 400) {
      throw HttpException('Login failed: ${resp.body}');
    }
    final data = json.decode(resp.body) as Map<String, dynamic>;
    await save(serverUrl, data['token'] as String);
  }

  Future<void> registerAndLogin({
    required String serverUrl,
    required String username,
    required String password,
    String? email,
    String locale = 'en',
  }) async {
    final payload = {
      'username': username,
      'password': password,
      if (email != null && email.isNotEmpty) 'email': email,
    };
    final resp = await client.post(
      _uri(serverUrl, 'register'),
      headers: {
        HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
        HttpHeaders.userAgentHeader: getAppNameHeader(),
        HttpHeaders.acceptLanguageHeader: locale,
      },
      body: json.encode(payload),
    );
    if (resp.statusCode >= 400) {
      throw HttpException('Registration failed: ${resp.body}');
    }
    await loginWithPassword(serverUrl: serverUrl, username: username, password: password);
  }
}
