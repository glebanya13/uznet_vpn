import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class IpGeoResult {
  final String ip;
  final String countryCode;
  final String country;
  final String region;
  final String city;
  final double? latitude;
  final double? longitude;
  final String flagEmoji;

  const IpGeoResult({
    required this.ip,
    required this.countryCode,
    required this.country,
    required this.region,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.flagEmoji,
  });

  String get displayLine {
    final c = country.trim();
    final t = city.trim();
    if (c.isNotEmpty && t.isNotEmpty) return '$c — $t';
    if (c.isNotEmpty) return c;
    if (ip.isNotEmpty) return ip;
    return 'Unknown';
  }

  factory IpGeoResult.fromIpWhoJson(Map<String, dynamic> j) {
    final ok = j['success'] == true;
    if (!ok) {
      throw FormatException(j['message']?.toString() ?? 'ipwho.is: success=false');
    }
    final flag = j['flag'];
    String emoji = '';
    if (flag is Map && flag['emoji'] is String) {
      emoji = flag['emoji'] as String;
    }
    if (emoji.isEmpty) {
      emoji = countryCodeToFlagEmoji(
        (j['country_code'] as String?)?.toUpperCase() ?? '',
      );
    }
    return IpGeoResult(
      ip: (j['ip'] as String?)?.trim() ?? '',
      countryCode: ((j['country_code'] as String?) ?? '').toUpperCase(),
      country: (j['country'] as String?)?.trim() ?? '',
      region: (j['region'] as String?)?.trim() ?? '',
      city: (j['city'] as String?)?.trim() ?? '',
      latitude: (j['latitude'] as num?)?.toDouble(),
      longitude: (j['longitude'] as num?)?.toDouble(),
      flagEmoji: emoji,
    );
  }
}

String countryCodeToFlagEmoji(String code) {
  final c = code.trim().toUpperCase();
  if (c.length != 2) return '🌐';
  const base = 0x1F1E6;
  return c
      .split('')
      .map((ch) => String.fromCharCode(base + ch.codeUnitAt(0) - 65))
      .join();
}

class IpGeoService {
  static Future<IpGeoResult> lookupPublicIp() async {
    final uri = Uri.parse('https://ipwho.is/');
    final resp = await http.get(uri).timeout(const Duration(seconds: 12));
    if (resp.statusCode != 200) {
      throw IpGeoLookupException('ipwho.is HTTP ${resp.statusCode}');
    }
    final decoded = jsonDecode(resp.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('ipwho.is: expected JSON object');
    }
    return IpGeoResult.fromIpWhoJson(decoded);
  }

  static Future<IpGeoResult> lookupIp(String ip) async {
    final clean = ip.trim();
    if (clean.isEmpty) {
      throw const FormatException('ipwho.is: empty IP');
    }
    final uri = Uri.parse('https://ipwho.is/${Uri.encodeComponent(clean)}');
    final resp = await http.get(uri).timeout(const Duration(seconds: 12));
    if (resp.statusCode != 200) {
      throw IpGeoLookupException('ipwho.is HTTP ${resp.statusCode}');
    }
    final decoded = jsonDecode(resp.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('ipwho.is: expected JSON object');
    }
    return IpGeoResult.fromIpWhoJson(decoded);
  }

  static Future<String> resolveHostToIpv4(String host) async {
    final h = host.trim();
    if (h.isEmpty) {
      throw const FormatException('empty host');
    }
    if (RegExp(r'^(\d{1,3}\.){3}\d{1,3}$').hasMatch(h)) {
      return h;
    }
    final results = await InternetAddress.lookup(
      h,
      type: InternetAddressType.any,
    ).timeout(const Duration(seconds: 12));
    for (final a in results) {
      if (a.type == InternetAddressType.IPv4) {
        return a.address;
      }
    }
    throw const SocketException('No IPv4 address for host');
  }
}

class IpGeoLookupException implements Exception {
  final String message;
  const IpGeoLookupException(this.message);
  @override
  String toString() => message;
}
