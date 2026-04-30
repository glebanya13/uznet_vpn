import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class ApiService {
  static const _base = 'http://217.60.249.102';

  static http.Client _buildClient() {
    final ioClient = HttpClient()
      ..badCertificateCallback = (_, __, ___) => true;
    return IOClient(ioClient);
  }

  static Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    final client = _buildClient();
    try {
      final resp = await client.post(
        Uri.parse('$_base$path'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(resp.body);
      if (resp.statusCode >= 400) {
        throw ApiException(data['detail'] ?? 'Server error ${resp.statusCode}');
      }
      return data as Map<String, dynamic>;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Connection error. Check your internet.');
    } finally {
      client.close();
    }
  }

  static Future<Map<String, dynamic>> _get(
    String path, {
    String? token,
  }) async {
    final client = _buildClient();
    try {
      final resp = await client.get(
        Uri.parse('$_base$path'),
        headers: {
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(resp.body);
      if (resp.statusCode >= 400) {
        throw ApiException(data['detail'] ?? 'Server error ${resp.statusCode}');
      }
      return data as Map<String, dynamic>;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Connection error. Check your internet.');
    } finally {
      client.close();
    }
  }

  static Future<AuthResult> register({
    required String email,
    required String name,
    required String password,
  }) async {
    final data = await _post('/api/register', {
      'email': email,
      'name': name,
      'password': password,
    });
    return AuthResult.fromJson(data);
  }

  static Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final data = await _post('/api/login', {
      'email': email,
      'password': password,
    });
    return AuthResult.fromJson(data);
  }

  static Future<Map<String, dynamic>> getProfile(String token) async {
    return await _get('/api/profile', token: token);
  }

  static Future<List<ServerInfo>> getServers(String token) async {
    final client = _buildClient();
    try {
      final resp = await client.get(
        Uri.parse('$_base/api/servers'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 15));

      if (resp.statusCode >= 400) {
        throw ApiException('Failed to load servers');
      }
      final decoded = jsonDecode(resp.body);
      if (decoded is! List) {
        throw ApiException(
          'Неверный формат /api/servers: ожидался JSON-массив, пришёл ${decoded.runtimeType}.',
        );
      }
      return decoded
          .map((e) => ServerInfo.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Connection error.');
    } finally {
      client.close();
    }
  }

  static Future<bool> checkHealth() async {
    try {
      final client = _buildClient();
      final resp = await client
          .get(Uri.parse('$_base/api/health'))
          .timeout(const Duration(seconds: 5));
      client.close();
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

class AuthResult {
  final String token;
  final String email;
  final String name;
  final String config;

  const AuthResult({
    required this.token,
    required this.email,
    required this.name,
    required this.config,
  });

  factory AuthResult.fromJson(Map<String, dynamic> j) => AuthResult(
        token: j['token'] as String,
        email: (j['user'] as Map)['email'] as String,
        name: (j['user'] as Map)['name'] as String? ?? '',
        config: j['config'] as String,
      );
}

class ServerInfo {
  final int id;
  final String name;
  final String host;
  final int port;
  final String protocol;
  final String security;
  final String country;
  final String flag;
  final int ping;

  const ServerInfo({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.protocol,
    required this.security,
    required this.country,
    required this.flag,
    required this.ping,
  });

  factory ServerInfo.fromJson(Map<String, dynamic> j) => ServerInfo(
        id: _jsonInt(j['id']),
        name: j['name'] as String,
        host: j['host'] as String,
        port: _jsonInt(j['port']),
        protocol: j['protocol'] as String,
        security: j['security'] as String,
        country: j['country'] as String,
        flag: j['flag'] as String,
        ping: _jsonInt(j['ping']),
      );

  static int _jsonInt(Object? v) {
    if (v is int) return v;
    if (v is num) return v.round();
    if (v is String) return int.tryParse(v.trim()) ?? 0;
    return 0;
  }
}
