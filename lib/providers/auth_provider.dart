import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  static const _keyToken = 'auth_token';
  static const _keyEmail = 'auth_email';
  static const _keyName  = 'auth_name';
  static const _keyConfig = 'auth_config';

  String? _token;
  String? _email;
  String? _name;
  String? _vpnConfig;

  bool get isLoggedIn => _token != null;
  String? get token    => _token;
  String? get email    => _email;
  String? get name     => _name;
  String? get vpnConfig => _vpnConfig;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token     = prefs.getString(_keyToken);
    _email     = prefs.getString(_keyEmail);
    _name      = prefs.getString(_keyName);
    _vpnConfig = prefs.getString(_keyConfig);
    notifyListeners();
  }

  Future<void> _save(AuthResult r) async {
    _token     = r.token;
    _email     = r.email;
    _name      = r.name;
    _vpnConfig = r.config;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken,  r.token);
    await prefs.setString(_keyEmail,  r.email);
    await prefs.setString(_keyName,   r.name);
    await prefs.setString(_keyConfig, r.config);
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final result = await ApiService.login(email: email, password: password);
    await _save(result);
  }

  Future<void> register(String email, String name, String password) async {
    final result = await ApiService.register(
      email: email,
      name: name,
      password: password,
    );
    await _save(result);
  }

  Future<void> logout() async {
    _token = _email = _name = _vpnConfig = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyEmail);
    await prefs.remove(_keyName);
    await prefs.remove(_keyConfig);
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    if (_token == null) return;
    try {
      final data = await ApiService.getProfile(_token!);
      final prefs = await SharedPreferences.getInstance();
      _name      = data['name'] as String? ?? _name;
      _vpnConfig = data['config'] as String? ?? _vpnConfig;
      if (_name != null) await prefs.setString(_keyName, _name!);
      if (_vpnConfig != null) await prefs.setString(_keyConfig, _vpnConfig!);
      notifyListeners();
    } catch (_) {}
  }
}
