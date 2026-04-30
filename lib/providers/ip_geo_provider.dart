import 'dart:async';

import 'package:flutter/foundation.dart';

import '../providers/vpn_provider.dart';
import '../services/ip_geo_service.dart';
import '../services/xray_remote_host.dart';

class IpGeoProvider extends ChangeNotifier {
  IpGeoResult? _clientGeo;
  IpGeoResult? _serverGeo;
  VpnStatus _lastStatus = VpnStatus.disconnected;
  bool _loading = true;
  String? _error;

  String? _prefetchHost;
  IpGeoResult? _prefetchedServer;

  IpGeoProvider();

  IpGeoResult? get _effective {
    switch (_lastStatus) {
      case VpnStatus.disconnected:
        return _clientGeo;
      case VpnStatus.connecting:
      case VpnStatus.connected:
      case VpnStatus.disconnecting:
        return _serverGeo ?? _clientGeo;
    }
  }

  IpGeoResult? get effective => _effective;

  IpGeoResult? get last => _effective;

  bool get loading => _loading;
  String? get error => _error;

  String get displayLabel =>
      _effective?.displayLine ?? (_loading ? 'Getting location…' : 'Location unavailable');

  String get countryCode =>
      (_effective?.countryCode.isNotEmpty == true) ? _effective!.countryCode : 'UN';

  String get flagEmoji => (_effective?.flagEmoji.isNotEmpty == true)
      ? _effective!.flagEmoji
      : countryCodeToFlagEmoji(countryCode);

  double? get latitude => _effective?.latitude;
  double? get longitude => _effective?.longitude;

  IpGeoResult? geoResultFor(VpnStatus appVpn) {
    switch (appVpn) {
      case VpnStatus.disconnected:
        return _clientGeo;
      case VpnStatus.connecting:
      case VpnStatus.connected:
      case VpnStatus.disconnecting:
        return _effective;
    }
  }

  double? latitudeFor(VpnStatus appVpn) => geoResultFor(appVpn)?.latitude;

  double? longitudeFor(VpnStatus appVpn) => geoResultFor(appVpn)?.longitude;

  String displayLabelFor(
    VpnStatus appVpn, [
    String Function(String key)? tr,
  ]) {
    final r = geoResultFor(appVpn);
    if (r != null) return r.displayLine;
    if (tr != null) {
      if (_loading) return tr('gettingLocation');
      return tr('locationUnavailable');
    }
    if (_loading) return 'Getting location…';
    return 'Location unavailable';
  }

  String countryCodeFor(VpnStatus appVpn) {
    final c = geoResultFor(appVpn)?.countryCode ?? '';
    return c.isNotEmpty ? c : 'UN';
  }

  String flagEmojiFor(VpnStatus appVpn) {
    final r = geoResultFor(appVpn);
    if (r != null && r.flagEmoji.isNotEmpty) return r.flagEmoji;
    return countryCodeToFlagEmoji(countryCodeFor(appVpn));
  }

  String cardSectionLabel(
    VpnStatus vpn, [
    String Function(String key)? tr,
  ]) {
    if (tr != null) {
      switch (vpn) {
        case VpnStatus.disconnected:
          return tr('yourIpSection');
        case VpnStatus.connecting:
        case VpnStatus.connected:
        case VpnStatus.disconnecting:
          return tr('vpnServerSection');
      }
    }
    switch (vpn) {
      case VpnStatus.disconnected:
        return 'YOUR IP';
      case VpnStatus.connecting:
      case VpnStatus.connected:
      case VpnStatus.disconnecting:
        return 'VPN SERVER';
    }
  }

  Future<void> _prefetchServerHost(String host) async {
    final h = host.trim();
    if (h.isEmpty) return;
    try {
      final ip = await IpGeoService.resolveHostToIpv4(h);
      final geo = await IpGeoService.lookupIp(ip);
      _prefetchHost = h;
      _prefetchedServer = geo;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> sync({
    required VpnStatus status,
    String? configSource,
  }) async {
    if (status == VpnStatus.disconnecting) {
      _lastStatus = status;
      _loading = false;
      notifyListeners();
      return;
    }

    if (status == VpnStatus.disconnected) {
      _lastStatus = VpnStatus.disconnected;
      _serverGeo = null;
      _error = null;
      _loading = true;
      notifyListeners();

      try {
        _clientGeo = await IpGeoService.lookupPublicIp();
        _error = null;

        final host = XrayRemoteHost.pickOutboundAddress(configSource ?? '');
        if (host != null && host.isNotEmpty) {
          if (_prefetchedServer == null || _prefetchHost != host) {
            unawaited(_prefetchServerHost(host));
          }
        } else {
          _prefetchHost = null;
          _prefetchedServer = null;
        }
      } catch (e) {
        _error = e.toString();
      } finally {
        _loading = false;
        notifyListeners();
      }
      return;
    }

    _lastStatus = status;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final host = XrayRemoteHost.pickOutboundAddress(configSource ?? '');
      if (host != null && host.isNotEmpty) {
        if (_prefetchHost == host && _prefetchedServer != null) {
          _serverGeo = _prefetchedServer;
        } else {
          final ip = await IpGeoService.resolveHostToIpv4(host);
          _serverGeo = await IpGeoService.lookupIp(ip);
          _prefetchHost = host;
          _prefetchedServer = _serverGeo;
        }
      } else {
        _serverGeo = null;
      }
      if (_serverGeo == null) {
        _clientGeo ??= await IpGeoService.lookupPublicIp();
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
