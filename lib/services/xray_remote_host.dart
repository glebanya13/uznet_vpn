import 'dart:convert';

import 'xray_config_resolver.dart';

class XrayRemoteHost {
  XrayRemoteHost._();

  static const _proxyProtocols = {
    'vless',
    'vmess',
    'trojan',
    'shadowsocks',
    'socks',
  };

  static String? pickOutboundAddress(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final core = XrayConfigResolver.toCoreJson(trimmed);
    if (core == null) return null;
    Map<String, dynamic> root;
    try {
      final d = jsonDecode(core);
      if (d is! Map) return null;
      root = Map<String, dynamic>.from(d.map((k, v) => MapEntry(k.toString(), v)));
    } catch (_) {
      return null;
    }
    final outs = root['outbounds'];
    if (outs is! List) return null;
    for (final o in outs) {
      if (o is! Map) continue;
      final p = o['protocol'];
      if (p is! String || !_proxyProtocols.contains(p.toLowerCase())) continue;
      final settings = o['settings'];
      if (settings is! Map) continue;
      final vnext = settings['vnext'];
      if (vnext is List) {
        for (final vn in vnext) {
          if (vn is! Map) continue;
          final a = vn['address'];
          if (a is String) {
            final h = a.trim();
            if (h.isNotEmpty) return h;
          }
        }
      }
      final servers = settings['servers'];
      if (servers is List) {
        for (final s in servers) {
          if (s is! Map) continue;
          final a = s['address'];
          if (a is String) {
            final h = a.trim();
            if (h.isNotEmpty) return h;
          }
        }
      }
    }
    return null;
  }
}
