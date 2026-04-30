import 'dart:convert';

import 'package:flutter_v2ray/flutter_v2ray.dart';

class XrayConfigResolver {
  XrayConfigResolver._();

  static bool _looksLikeShareLink(String s) {
    final lower = s.toLowerCase();
    return lower.startsWith('vless://') ||
        lower.startsWith('vmess://') ||
        lower.startsWith('trojan://') ||
        lower.startsWith('ss://') ||
        lower.startsWith('socks://');
  }

  static String? toCoreJson(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    if (_looksLikeShareLink(trimmed)) {
      try {
        final parsed = FlutterV2ray.parseFromURL(trimmed);
        return parsed.getFullConfiguration();
      } catch (_) {
        return null;
      }
    }

    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is! Map) return null;
      final map = Map<String, dynamic>.from(
        decoded.map((k, v) => MapEntry(k.toString(), v)),
      );
      if (!map.containsKey('outbounds')) return null;
      return jsonEncode(map);
    } catch (_) {
      return null;
    }
  }
}
