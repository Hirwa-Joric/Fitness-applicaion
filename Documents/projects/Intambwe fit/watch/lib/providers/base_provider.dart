import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';

import 'auth.dart';

class BaseProvider {
  final _logger = Logger('WatchBaseProvider');
  AuthProvider auth;
  late http.Client client;

  BaseProvider(this.auth, [http.Client? client]) : client = client ?? http.Client();

  Map<String, String> _headers({bool authz = true}) => {
        HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
        HttpHeaders.userAgentHeader: auth.getAppNameHeader(),
        if (authz) HttpHeaders.authorizationHeader: 'Token ${auth.token}'
      };

  Uri makeUrl(String path, {int? id, String? objectMethod, Map<String, dynamic>? query}) {
    final base = auth.serverUrl!;
    final segments = <String>[base, 'api', 'v2', path];
    if (id != null) segments.add('$id');
    if (objectMethod != null) segments.add(objectMethod);
    final uri = Uri.parse(segments.join('/')).replace(queryParameters: query);
    _logger.finest('URL: $uri');
    return uri;
  }

  Future<dynamic> get(Uri uri) async {
    final r = await client.get(uri, headers: _headers());
    if (r.statusCode >= 400) {
      throw HttpException('GET ${uri.toString()} -> ${r.statusCode}: ${r.body}');
    }
    return json.decode(utf8.decode(r.bodyBytes));
  }

  Future<Map<String, dynamic>> post(Uri uri, Map<String, dynamic> body) async {
    final r = await client.post(uri, headers: _headers(), body: json.encode(body));
    if (r.statusCode >= 400) {
      throw HttpException('POST ${uri.toString()} -> ${r.statusCode}: ${r.body}');
    }
    final raw = utf8.decode(r.bodyBytes);
    if (raw.trim().isEmpty) return <String, dynamic>{};
    try {
      return json.decode(raw) as Map<String, dynamic>;
    } catch (_) {
      // Some endpoints may return plain text or empty on success
      return <String, dynamic>{};
    }
  }

  Future<Map<String, dynamic>> patch(Uri uri, Map<String, dynamic> body) async {
    final r = await client.patch(uri, headers: _headers(), body: json.encode(body));
    if (r.statusCode >= 400) {
      throw HttpException('PATCH ${uri.toString()} -> ${r.statusCode}: ${r.body}');
    }
    final raw = utf8.decode(r.bodyBytes);
    if (raw.trim().isEmpty) return <String, dynamic>{};
    try {
      return json.decode(raw) as Map<String, dynamic>;
    } catch (_) {
      return <String, dynamic>{};
    }
  }
}
