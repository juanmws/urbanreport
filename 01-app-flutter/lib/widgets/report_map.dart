import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class ReportMap extends StatefulWidget {
  final double latitude;
  final double longitude;
  final double height;
  final bool interactive;
  final void Function(double latitude, double longitude)? onTap;

  const ReportMap({
    super.key,
    required this.latitude,
    required this.longitude,
    this.height = 180,
    this.interactive = true,
    this.onTap,
  });

  @override
  State<ReportMap> createState() => _ReportMapState();
}

class _ReportMapState extends State<ReportMap> {
  final MapController _controller = MapController();

  @override
  void didUpdateWidget(covariant ReportMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.latitude != widget.latitude ||
        oldWidget.longitude != widget.longitude) {
      _controller.move(
        LatLng(widget.latitude, widget.longitude),
        _controller.camera.zoom,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final point = LatLng(widget.latitude, widget.longitude);

    return SizedBox(
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: point,
            initialZoom: 16,
            interactionOptions: InteractionOptions(
              flags: widget.interactive
                  ? InteractiveFlag.pinchZoom | InteractiveFlag.drag
                  : InteractiveFlag.none,
            ),
            onTap: widget.onTap == null
                ? null
                : (_, latlng) =>
                      widget.onTap!(latlng.latitude, latlng.longitude),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.urbanreport.app',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: point,
                  width: 44,
                  height: 44,
                  alignment: Alignment.topCenter,
                  child: Icon(
                    Icons.location_pin,
                    size: 40,
                    color: scheme.primary,
                    shadows: [
                      Shadow(
                        color: scheme.primary.withValues(alpha: 0.5),
                        blurRadius: 12,
                      ),
                      const Shadow(
                        color: Colors.black26,
                        offset: Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SimpleAttributionWidget(
              source: Text('OpenStreetMap contributors'),
            ),
          ],
        ),
      ),
    );
  }
}
