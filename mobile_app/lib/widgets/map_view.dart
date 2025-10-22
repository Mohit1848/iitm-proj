import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapView extends StatelessWidget {
  final double lat;
  final double lon;
  final List<LatLng>? polygon;

  const MapView({
    super.key,
    required this.lat,
    required this.lon,
    this.polygon,
  });

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        center: LatLng(lat, lon),
        zoom: 15.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.plantwhisperer.lite',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: LatLng(lat, lon),
              width: 40,
              height: 40,
              builder: (context) => const Icon(
                Icons.location_on,
                color: Colors.red,
                size: 40,
              ),
            ),
          ],
        ),
        if (polygon != null)
          PolygonLayer(
            polygons: [
              Polygon(
                points: polygon!,
                color: Colors.green.withOpacity(0.3),
                borderColor: Colors.green,
                borderStrokeWidth: 2,
              ),
            ],
          ),
      ],
    );
  }
}
