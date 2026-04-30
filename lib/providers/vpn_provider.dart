import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';

import '../services/xray_config_resolver.dart';
import '../services/xray_vpn_profile_patch.dart';

enum VpnStatus { disconnected, connecting, connected, disconnecting }

class VpnProvider extends ChangeNotifier {
  VpnStatus _status = VpnStatus.disconnected;
  String _connectionTime = '00:00:00';
  String _customConfig = '';
  final List<String> _logs = [];

  String? _accountVpnConfig;

  FlutterV2ray? _v2ray;
  bool _v2rayInited = false;
  Future<void>? _v2rayInitFuture;
  Timer? _connectWatchdog;

  VpnStatus get status => _status;
  String get connectionTime => _connectionTime;
  String get customConfig => _customConfig;
  List<String> get logs => List.unmodifiable(_logs);

  bool get isConnected => _status == VpnStatus.connected;
  bool get isConnecting =>
      _status == VpnStatus.connecting || _status == VpnStatus.disconnecting;

  void setAccountVpnConfig(String? config) {
    _accountVpnConfig = config?.trim().isEmpty == true ? null : config?.trim();
    notifyListeners();
  }

  Future<void> _stopNativeTunnel() async {
    if (!Platform.isAndroid || _v2ray == null) return;
    try {
      await _v2ray!.stopV2Ray();
    } catch (e) {
      _addLog('WARN', 'stopV2Ray: $e');
    }
  }

  void _cancelConnectWatchdog() {
    _connectWatchdog?.cancel();
    _connectWatchdog = null;
  }

  void _armConnectWatchdog() {
    _cancelConnectWatchdog();
    _connectWatchdog = Timer(const Duration(seconds: 30), () {
      if (_status != VpnStatus.connecting) return;
      _addLog(
        'ERROR',
        'Таймаут подключения: ядро не сообщило CONNECTED (часто эмулятор без сети к серверу или неверный конфиг). '
        'Проверьте VLESS и сеть; на эмуляторе используйте образ с Google Play.',
      );
      unawaited(_stopNativeTunnel());
      _status = VpnStatus.disconnected;
      _connectionTime = '00:00:00';
      notifyListeners();
    });
  }

  void forceDisconnect() {
    _cancelConnectWatchdog();
    unawaited(_stopNativeTunnel());
    _status = VpnStatus.disconnected;
    _connectionTime = '00:00:00';
    _logs.clear();
    notifyListeners();
  }

  void _onV2rayStatus(V2RayStatus s) {
    switch (s.state) {
      case 'CONNECTED':
        _cancelConnectWatchdog();
        if (_status != VpnStatus.connected) {
          _connectionTime = s.duration;
          _status = VpnStatus.connected;
          _addLog('INFO', 'VPN tunnel active');
          notifyListeners();
        } else if (s.duration != _connectionTime) {
          _connectionTime = s.duration;
          notifyListeners();
        }
        break;
      case 'CONNECTING':
        if (_status == VpnStatus.disconnected) {
          _status = VpnStatus.connecting;
          notifyListeners();
        }
        break;
      case 'DISCONNECTED':
        _connectionTime = '00:00:00';
        if (_status == VpnStatus.disconnecting) {
          break;
        }
        if (_status == VpnStatus.connected) {
          _status = VpnStatus.disconnected;
          _addLog('WARN', 'Tunnel closed unexpectedly');
          notifyListeners();
        } else if (_status == VpnStatus.connecting) {
          _cancelConnectWatchdog();
          _status = VpnStatus.disconnected;
          _addLog(
            'WARN',
            'Соединение прервалось до CONNECTED. Часто на эмуляторе: образ с Google Play / Google APIs, '
            'в диалоге VPN нажать «ОК», рабочий VLESS до сервера из сети эмулятора. '
            'Если только что обновили приложение — сделайте полную пересборку (flutter clean).',
          );
          notifyListeners();
        }
        break;
      default:
        break;
    }
  }

  Future<void> _ensureV2rayInited() async {
    if (!Platform.isAndroid) return;
    if (_v2rayInited) return;
    if (_v2rayInitFuture != null) {
      await _v2rayInitFuture;
      return;
    }
    _v2ray = FlutterV2ray(onStatusChanged: _onV2rayStatus);
    _v2rayInitFuture = _v2ray!.initializeV2Ray(
      notificationIconResourceType: 'mipmap',
      notificationIconResourceName: 'ic_launcher',
    );
    try {
      await _v2rayInitFuture;
      _v2rayInited = true;
      unawaited(_fetchCoreVersionForLogs());
    } catch (e) {
      _v2ray = null;
      _v2rayInited = false;
      _addLog('ERROR', 'initV2Ray failed: $e');
      rethrow;
    } finally {
      _v2rayInitFuture = null;
    }
  }

  Future<void> _fetchCoreVersionForLogs() async {
    if (_v2ray == null) return;
    try {
      final ver = await _v2ray!.getCoreVersion();
      _addLog('INFO', 'Core: $ver');
      notifyListeners();
    } catch (_) {}
  }

  String? _activeConfigSource() {
    if (_customConfig.trim().isNotEmpty) return _customConfig.trim();
    if (_accountVpnConfig != null && _accountVpnConfig!.trim().isNotEmpty) {
      return _accountVpnConfig!.trim();
    }
    return null;
  }

  String? get activeVpnConfigSource => _activeConfigSource();

  Future<void> connect() async {
    if (_status != VpnStatus.disconnected) return;
    _cancelConnectWatchdog();

    final source = _activeConfigSource();
    if (source == null) {
      _addLog(
        'ERROR',
        'Нет конфигурации: войдите в аккаунт или вставьте VLESS/VMess ссылку в настройках.',
      );
      notifyListeners();
      return;
    }

    final jsonConfig = XrayConfigResolver.toCoreJson(source);
    if (jsonConfig == null) {
      _addLog('ERROR', 'Некорректная конфигурация (ожидается vless://… или JSON).');
      notifyListeners();
      return;
    }

    if (!Platform.isAndroid) {
      _addLog(
        'ERROR',
        'Реальный VPN через Xray доступен только на Android. iOS в этом пакете не реализован.',
      );
      notifyListeners();
      return;
    }

    _status = VpnStatus.connecting;
    _addLog('INFO', 'Connecting VPN…');
    notifyListeners();

    try {
      await _ensureV2rayInited();
    } catch (_) {
      _status = VpnStatus.disconnected;
      notifyListeners();
      return;
    }

    final ok = await _v2ray!.requestPermission();
    if (!ok) {
      _status = VpnStatus.disconnected;
      _addLog('ERROR', 'Разрешение VPN отклонено');
      notifyListeners();
      return;
    }

    final tunConfig = XrayVpnProfilePatch.apply(jsonConfig);
    _addLog('INFO', 'Профиль подготовлен для VPN (DNS и маршрутизация).');

    try {
      await _v2ray!.startV2Ray(
        remark: 'UzNet VPN',
        config: tunConfig,
        proxyOnly: false,
        notificationDisconnectButtonName: 'DISCONNECT',
      );
      if (_status == VpnStatus.connecting) {
        _armConnectWatchdog();
      }
    } on PlatformException catch (e) {
      _cancelConnectWatchdog();
      _status = VpnStatus.disconnected;
      _addLog(
        'ERROR',
        e.message ?? e.code,
      );
      notifyListeners();
    } catch (e) {
      _cancelConnectWatchdog();
      _status = VpnStatus.disconnected;
      _addLog('ERROR', 'startV2Ray: $e');
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    if (_status != VpnStatus.connected && _status != VpnStatus.connecting) {
      return;
    }
    _cancelConnectWatchdog();
    _status = VpnStatus.disconnecting;
    _addLog('INFO', 'Disconnecting…');
    notifyListeners();

    await _stopNativeTunnel();

    _status = VpnStatus.disconnected;
    _connectionTime = '00:00:00';
    _addLog('INFO', 'Disconnected');
    notifyListeners();
  }

  void saveConfig(String config) {
    _customConfig = config.trim();
    if (_customConfig.isNotEmpty) {
      _addLog('INFO', 'Custom config saved');
    }
    notifyListeners();
  }

  void clearLogs() {
    _logs.clear();
    notifyListeners();
  }

  void _addLog(String level, String message) {
    final now = DateTime.now();
    final ts =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    _logs.add('[$ts] [$level] $message');
  }

  @override
  void dispose() {
    _cancelConnectWatchdog();
    unawaited(_stopNativeTunnel());
    super.dispose();
  }
}
