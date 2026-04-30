import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../providers/vpn_provider.dart';

const _kMapTileUrl =
    'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png';

class VpnMapView extends StatefulWidget {
  final VpnStatus status;
  final String serverCountry;
  final String serverName;
  final double? geoLat;
  final double? geoLng;

  const VpnMapView({
    super.key,
    required this.status,
    required this.serverCountry,
    required this.serverName,
    this.geoLat,
    this.geoLng,
  });

  @override
  State<VpnMapView> createState() => _VpnMapViewState();
}

class _VpnMapViewState extends State<VpnMapView> with SingleTickerProviderStateMixin {
  late final MapController _mapController;

  late AnimationController _camCtrl;
  late Animation<double> _camLat;
  late Animation<double> _camLng;
  late Animation<double> _camZoom;

  static const Curve _kCameraCurve = Cubic(0.33, 0.0, 0.2, 1.0);

  static const _worldCenter = LatLng(20.0, 15.0);
  static const _worldZoom = 1.8;
  static const _serverZoom = 5.5;

  LatLng get _pinLatLng {
    final la = widget.geoLat;
    final lo = widget.geoLng;
    if (la != null && lo != null) {
      return LatLng(la, lo);
    }
    return _ServerLatLng.forCountry(widget.serverCountry);
  }

  void _onCameraTick() {
    if (!mounted) return;
    if (_camCtrl.isAnimating) {
      _mapController.move(
        LatLng(_camLat.value, _camLng.value),
        _camZoom.value,
      );
    }
  }

  void _onCameraStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      if (!mounted) return;
      _mapController.move(
        LatLng(_camLat.value, _camLng.value),
        _camZoom.value,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    _camCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )
      ..addListener(_onCameraTick)
      ..addStatusListener(_onCameraStatus);

    _initCamera(_worldCenter, _worldCenter, _worldZoom, _worldZoom);
  }

  @override
  void didUpdateWidget(VpnMapView old) {
    super.didUpdateWidget(old);
    if (old.status != widget.status) {
      _onStatusChange(old.status, widget.status);
    }
    final pinMoved = old.geoLat != widget.geoLat ||
        old.geoLng != widget.geoLng ||
        old.serverCountry != widget.serverCountry;
    if (pinMoved && _showMarker) {
      if (_camCtrl.isAnimating) {
        _camCtrl.stop();
      }
      final c = _mapController.camera.center;
      final z = _mapController.camera.zoom;
      _initCamera(c, _pinLatLng, z, _serverZoom);
      _camCtrl.forward(from: 0);
    }
  }

  void _initCamera(LatLng from, LatLng to, double zFrom, double zTo) {
    _camLat = Tween<double>(begin: from.latitude, end: to.latitude).animate(
        CurvedAnimation(parent: _camCtrl, curve: _kCameraCurve));
    _camLng = Tween<double>(begin: from.longitude, end: to.longitude).animate(
        CurvedAnimation(parent: _camCtrl, curve: _kCameraCurve));
    _camZoom = Tween<double>(begin: zFrom, end: zTo).animate(
      CurvedAnimation(
        parent: _camCtrl,
        curve: const Interval(0.18, 1.0, curve: Curves.easeOutCubic),
      ),
    );
  }

  void _onStatusChange(VpnStatus from, VpnStatus to) {
    final currentCenter = _mapController.camera.center;
    final currentZoom = _mapController.camera.zoom;

    if (to == VpnStatus.connecting || to == VpnStatus.connected) {
      _initCamera(currentCenter, _pinLatLng, currentZoom, _serverZoom);
      _camCtrl.forward(from: 0);
    } else if (to == VpnStatus.disconnected) {
      if (_camCtrl.isAnimating) {
        _camCtrl.stop();
      }
      if (_hasPin) {
        _initCamera(currentCenter, _pinLatLng, currentZoom, _serverZoom);
      } else {
        _initCamera(currentCenter, _worldCenter, currentZoom, _worldZoom);
      }
      _camCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _camCtrl.removeListener(_onCameraTick);
    _camCtrl.removeStatusListener(_onCameraStatus);
    _camCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  bool get _hasPin => widget.geoLat != null && widget.geoLng != null;

  bool get _showMarker =>
      _hasPin &&
      (widget.status == VpnStatus.disconnected ||
          widget.status == VpnStatus.connecting ||
          widget.status == VpnStatus.connected ||
          widget.status == VpnStatus.disconnecting);

  Color get _markerColor {
    switch (widget.status) {
      case VpnStatus.disconnected:
        return const Color(0xFF60A5FA);
      case VpnStatus.connected:
        return const Color(0xFF22C55E);
      case VpnStatus.connecting:
      case VpnStatus.disconnecting:
        return const Color(0xFFF59E0B);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: const Color(0xFF0A0A0A)),
        RepaintBoundary(
          child: FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: LatLng(20.0, 15.0),
              initialZoom: 1.8,
              backgroundColor: Color(0xFF0A0A0A),
              interactionOptions:
                  InteractionOptions(flags: InteractiveFlag.none),
            ),
            children: [
              TileLayer(
                urlTemplate: _kMapTileUrl,
                userAgentPackageName: 'uz.uznet.vpn',
                panBuffer: 0,
                keepBuffer: 0,
                tileDisplay: const TileDisplay.instantaneous(opacity: 1),
                errorTileCallback: (tile, error, stackTrace) {},
              ),
              if (_showMarker)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _pinLatLng,
                      width: 120,
                      height: 120,
                      child: RepaintBoundary(
                        child: _StaticMapPin(
                          color: _markerColor,
                          label: widget.serverName,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.28, 0.55, 0.72, 1.0],
              colors: [
                Color(0xF00A0A0A),
                Color(0x880A0A0A),
                Color(0x660A0A0A),
                Color(0x880A0A0A),
                Color(0xF00A0A0A),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StaticMapPin extends StatelessWidget {
  final Color color;
  final String label;

  const _StaticMapPin({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    const ringScale = 1.7;
    const ringOpacity = 0.225;
    const ring2Scale = 1.375;
    const ring2Opacity = 0.125;

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.scale(
            scale: ringScale,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: color.withValues(alpha: ringOpacity), width: 1.5),
              ),
            ),
          ),
          Transform.scale(
            scale: ring2Scale,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: ring2Opacity),
              ),
            ),
          ),
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.7),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF0D0D14).withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: color.withValues(alpha: 0.4), width: 1),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: color,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServerLatLng {
  static const Map<String, LatLng> locations = {
    'UZ': LatLng(41.2995, 69.2401),
    'US': LatLng(37.7749, -122.4194),
    'DE': LatLng(52.5200, 13.4050),
    'JP': LatLng(35.6762, 139.6503),
    'SG': LatLng(1.3521, 103.8198),
    'GB': LatLng(51.5074, -0.1278),
    'RU': LatLng(55.7558, 37.6173),
    'NL': LatLng(52.3676, 4.9041),
  };

  static LatLng forCountry(String code) =>
      locations[code.toUpperCase()] ?? const LatLng(20.0, 15.0);
}
