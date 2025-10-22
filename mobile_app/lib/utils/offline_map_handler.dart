import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class OfflineMapHandler {
  static const String offlineTileUrl = 'assets/maps/{z}/{x}/{y}.png';

  static TileLayer getOfflineTileLayer() {
    return TileLayer(
      urlTemplate: offlineTileUrl,
      userAgentPackageName: 'com.plantwhisperer.lite',
      fallbackUrl: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    );
  }

  static List<LatLng> createFieldPolygon(double lat, double lon, double offsetKm) {
    // Approximate: 1 degree latitude ≈ 111 km
    const double kmToDeg = 0.009;
    final offset = offsetKm * kmToDeg;
    return [
      LatLng(lat - offset, lon - offset),
      LatLng(lat - offset, lon + offset),
      LatLng(lat + offset, lon + offset),
      LatLng(lat + offset, lon - offset),
    ];
  }

  static LatLngBounds getFieldBounds(List<LatLng> polygon) {
    double minLat = polygon.first.latitude;
    double maxLat = polygon.first.latitude;
    double minLon = polygon.first.longitude;
    double maxLon = polygon.first.longitude;

    for (final point in polygon) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLon) minLon = point.longitude;
      if (point.longitude > maxLon) maxLon = point.longitude;
    }
    return LatLngBounds(
      LatLng(minLat, minLon),
      LatLng(maxLat, maxLon),
    );
  }

  static double calculateFieldArea(List<LatLng> polygon) {
    // Simplified area calculation using shoelace formula
    // Returns approximate area in m²
    double area = 0;
    final int n = polygon.length;

    for (int i = 0; i < n; i++) {
      final int j = (i + 1) % n;
      area += polygon[i].longitude * polygon[j].latitude;
      area -= polygon[j].longitude * polygon[i].latitude;
    }
    area = area.abs() / 2.0;

    // Convert from degrees² to m² (very approximate)
    // 1 degree latitude ≈ 111,000 m
    const double degToM = 111000;

    return area * degToM * degToM;
  }

  static LatLng getCentroid(List<LatLng> polygon) {
    double lat = 0;
    double lon = 0;

    for (final point in polygon) {
      lat += point.latitude;
      lon += point.longitude;
    }

    return LatLng(
      lat / polygon.length,
      lon / polygon.length,
    );
  }
}
