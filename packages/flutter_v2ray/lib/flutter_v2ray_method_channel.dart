import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'model/v2ray_status.dart' show V2RayStatus;

import 'flutter_v2ray_platform_interface.dart';

int _asInt(Object? v) {
  if (v == null) return 0;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ?? 0;
}

String _asString(Object? v, [String fallback = '']) {
  if (v == null) return fallback;
  return v.toString();
}

/// An implementation of [FlutterV2rayPlatform] that uses method channels.
///
/// Patched for UzNet: upstream used [int.parse] on event fields; the platform
/// codec may deliver [int]s, which throws and **kills the status stream** so the
/// app stays on "CONNECTING" forever. Also adds [onError] and cancels the prior
/// subscription on re-init.
class MethodChannelFlutterV2ray extends FlutterV2rayPlatform {
  @visibleForTesting
  final methodChannel = const MethodChannel('flutter_v2ray');
  final eventChannel = const EventChannel('flutter_v2ray/status');

  StreamSubscription<dynamic>? _statusSub;

  @override
  Future<void> initializeV2Ray({
    required void Function(V2RayStatus status) onStatusChanged,
    required String notificationIconResourceType,
    required String notificationIconResourceName,
  }) async {
    await _statusSub?.cancel();
    _statusSub = eventChannel.receiveBroadcastStream().listen(
      (dynamic rawEvent) {
        if (rawEvent == null) return;
        try {
          final event = rawEvent as List<dynamic>;
          if (event.length < 6) return;
          onStatusChanged.call(V2RayStatus(
            duration: _asString(event[0], '00:00:00'),
            uploadSpeed: _asInt(event[1]),
            downloadSpeed: _asInt(event[2]),
            upload: _asInt(event[3]),
            download: _asInt(event[4]),
            state: _asString(event[5], 'DISCONNECTED'),
          ));
        } catch (e, st) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: e,
              stack: st,
              library: 'flutter_v2ray',
            ),
          );
        }
      },
      onError: (Object e, StackTrace st) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: e,
            stack: st,
            library: 'flutter_v2ray',
          ),
        );
      },
    );
    await methodChannel.invokeMethod(
      'initializeV2Ray',
      {
        "notificationIconResourceType": notificationIconResourceType,
        "notificationIconResourceName": notificationIconResourceName,
      },
    );
  }

  @override
  Future<void> startV2Ray({
    required String remark,
    required String config,
    required String notificationDisconnectButtonName,
    List<String>? blockedApps,
    List<String>? bypassSubnets,
    bool proxyOnly = false,
  }) async {
    await methodChannel.invokeMethod('startV2Ray', {
      "remark": remark,
      "config": config,
      "blocked_apps": blockedApps,
      "bypass_subnets": bypassSubnets,
      "proxy_only": proxyOnly,
      "notificationDisconnectButtonName": notificationDisconnectButtonName,
    });
  }

  @override
  Future<void> stopV2Ray() async {
    await methodChannel.invokeMethod('stopV2Ray');
  }

  @override
  Future<int> getServerDelay(
      {required String config, required String url}) async {
    return await methodChannel.invokeMethod('getServerDelay', {
      "config": config,
      "url": url,
    });
  }

  @override
  Future<int> getConnectedServerDelay(String url) async {
    return await methodChannel
        .invokeMethod('getConnectedServerDelay', {"url": url});
  }

  @override
  Future<bool> requestPermission() async {
    return (await methodChannel.invokeMethod('requestPermission')) ?? false;
  }

  @override
  Future<String> getCoreVersion() async {
    return await methodChannel.invokeMethod('getCoreVersion');
  }
}
