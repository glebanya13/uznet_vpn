import 'dart:convert';

class XrayVpnProfilePatch {
  XrayVpnProfilePatch._();

  static const _defaultDns = ['1.1.1.1', '8.8.8.8'];

  static const _proxyProtocols = {
    'vless',
    'vmess',
    'trojan',
    'shadowsocks',
    'socks',
  };

  static String apply(String jsonStr) {
    final decoded = jsonDecode(jsonStr);
    if (decoded is! Map) return jsonStr;
    final root = _mapFrom(decoded);

    final outbounds = root['outbounds'];
    final proxyTag = _inferProxyOutboundTag(outbounds);
    final hasDirect = _hasOutboundTag(outbounds, 'direct');

    root['dns'] = _normalizeDnsBlock(root['dns']);
    root['routing'] = _normalizeRouting(root['routing'], proxyTag, hasDirect);
    _enableSocksSniffing(root['inbounds']);
    _ensureProxyOutboundFirst(root);
    _coerceRemoteOutboundPortsToInt(root);

    return jsonEncode(root);
  }

  static void _ensureProxyOutboundFirst(Map<String, dynamic> root) {
    final outs = root['outbounds'];
    if (outs is! List || outs.length < 2) return;
    var idx = -1;
    for (var i = 0; i < outs.length; i++) {
      final o = outs[i];
      if (o is! Map) continue;
      final p = o['protocol'];
      if (p is String && _proxyProtocols.contains(p.toLowerCase())) {
        idx = i;
        break;
      }
    }
    if (idx > 0) {
      final proxy = outs.removeAt(idx);
      outs.insert(0, proxy);
    }
  }

  static void _coerceRemoteOutboundPortsToInt(Map<String, dynamic> root) {
    final outs = root['outbounds'];
    if (outs is! List) return;
    for (final o in outs) {
      if (o is! Map) continue;
      final settings = o['settings'];
      if (settings is! Map) continue;
      final vnext = settings['vnext'];
      if (vnext is List) {
        for (final vn in vnext) {
          if (vn is Map) _setPortAsIntIfPresent(vn);
        }
      }
      final servers = settings['servers'];
      if (servers is List) {
        for (final s in servers) {
          if (s is Map) _setPortAsIntIfPresent(s);
        }
      }
    }
  }

  static void _setPortAsIntIfPresent(Map map) {
    final p = map['port'];
    if (p == null) return;
    if (p is int) return;
    if (p is num) {
      map['port'] = p.toInt();
      return;
    }
    if (p is String) {
      final v = int.tryParse(p.trim());
      if (v != null) map['port'] = v;
    }
  }

  static Map<String, dynamic> _mapFrom(Object? v) {
    if (v is Map) {
      return v.map((k, val) => MapEntry(k.toString(), val));
    }
    return {};
  }

  static String _inferProxyOutboundTag(dynamic outbounds) {
    if (outbounds is! List) return 'proxy';
    for (final o in outbounds) {
      if (o is! Map) continue;
      final p = o['protocol'];
      if (p is! String) continue;
      if (!_proxyProtocols.contains(p.toLowerCase())) continue;
      final t = o['tag'];
      if (t is String && t.isNotEmpty) return t;
    }
    return 'proxy';
  }

  static bool _hasOutboundTag(dynamic outbounds, String tag) {
    if (outbounds is! List) return false;
    for (final o in outbounds) {
      if (o is Map && o['tag'] == tag) return true;
    }
    return false;
  }

  static Map<String, dynamic> _normalizeDnsBlock(dynamic dns) {
    final ips = <String>[];
    if (dns is Map && dns['servers'] is List) {
      for (final s in dns['servers'] as List) {
        if (s is String) {
          final t = s.trim();
          if (_isPlainDnsHost(t)) ips.add(t);
        } else if (s is Map) {
          final addr = s['address'];
          if (addr is String && _isPlainDnsHost(addr.trim())) {
            ips.add(addr.trim());
          }
        }
      }
    }
    if (ips.isEmpty) {
      ips.addAll(_defaultDns);
    }
    return {'servers': ips};
  }

  static bool _isPlainDnsHost(String s) {
    if (s.isEmpty || s.contains('://')) return false;
    return RegExp(r'^[\d.:a-fA-F]+$').hasMatch(s) || RegExp(r'^[a-zA-Z0-9.-]+$').hasMatch(s);
  }

  static Map<String, dynamic> _normalizeRouting(
    dynamic routing,
    String proxyTag,
    bool hasDirect,
  ) {
    final r = routing is Map
        ? routing.map((k, v) => MapEntry(k.toString(), v))
        : <String, dynamic>{};

    r['domainStrategy'] ??= 'AsIs';

    final rules = <dynamic>[];
    if (r['rules'] is List) {
      for (final e in r['rules'] as List) {
        rules.add(e);
      }
    }

    if (hasDirect) {
      final privateRule = {
        'type': 'field',
        'ip': [
          '10.0.0.0/8',
          '172.16.0.0/12',
          '192.168.0.0/16',
          '127.0.0.0/8',
          'fc00::/7',
          'fe80::/10',
        ],
        'outboundTag': 'direct',
      };
      if (!_hasPrivateLanRule(rules)) {
        rules.insert(0, privateRule);
      }
    }

    _fixFieldRulesWithoutMatchers(rules);

    if (!_endsWithCatchAllTo(rules, proxyTag)) {
      rules.add({
        'type': 'field',
        'network': 'tcp,udp',
        'outboundTag': proxyTag,
      });
    }

    r['rules'] = rules;
    return r;
  }

  static const _fieldRuleMatcherKeys = {
    'domain',
    'domains',
    'ip',
    'port',
    'sourcePort',
    'network',
    'source',
    'sourceIp',
    'user',
    'inboundTag',
    'protocol',
    'attrs',
    'clientIp',
  };

  static bool _fieldRuleHasMatcher(Map<dynamic, dynamic> rule) {
    for (final key in _fieldRuleMatcherKeys) {
      if (!rule.containsKey(key)) continue;
      final v = rule[key];
      if (v == null) continue;
      if (v is String && v.trim().isEmpty) continue;
      if (v is List && v.isEmpty) continue;
      return true;
    }
    return false;
  }

  static void _fixFieldRulesWithoutMatchers(List<dynamic> rules) {
    for (var i = 0; i < rules.length; i++) {
      final e = rules[i];
      if (e is! Map) continue;
      final m = Map<dynamic, dynamic>.from(e);
      if (m['type'] != 'field') continue;
      final outbound = m['outboundTag'];
      if (outbound == null) continue;
      if (outbound is String && outbound.isEmpty) continue;
      if (!_fieldRuleHasMatcher(m)) {
        m['network'] = 'tcp,udp';
      }
      rules[i] = m;
    }
  }

  static bool _hasPrivateLanRule(List<dynamic> rules) {
    for (final e in rules) {
      if (e is! Map) continue;
      if (e['outboundTag'] != 'direct') continue;
      final ip = e['ip'];
      if (ip is List && ip.any((x) => x.toString().contains('192.168'))) return true;
    }
    return false;
  }

  static bool _endsWithCatchAllTo(List<dynamic> rules, String proxyTag) {
    if (rules.isEmpty) return false;
    final last = rules.last;
    if (last is! Map) return false;
    final m = Map<dynamic, dynamic>.from(last);
    if (m['outboundTag'] != proxyTag || m['type'] != 'field') return false;
    return _fieldRuleHasMatcher(m);
  }

  static void _enableSocksSniffing(dynamic inbounds) {
    if (inbounds is! List) return;
    for (var i = 0; i < inbounds.length; i++) {
      final e = inbounds[i];
      if (e is! Map) continue;
      if (e['protocol'] != 'socks') continue;
      final m = e.map((k, v) => MapEntry(k.toString(), v));
      m['sniffing'] = {
        'enabled': true,
        'destOverride': ['http', 'tls', 'quic'],
        'metadataOnly': false,
        'routeOnly': true,
      };
      inbounds[i] = m;
      break;
    }
  }
}
