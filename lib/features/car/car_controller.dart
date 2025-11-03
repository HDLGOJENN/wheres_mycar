import 'package:geocoding/geocoding.dart' as geo;
import 'package:url_launcher/url_launcher.dart';
import 'location_service.dart';
import 'storage.dart';

class CarController {
  /// Guarda la ubicación actual y devuelve coordenadas + dirección
  static Future<({double lat, double lng, String address})> rememberHere() async {
    final ok = await LocationService.ensurePermission();
    if (!ok) {
      throw 'Activa el GPS y concede permisos de ubicación.';
    }

    final pos = await LocationService.current();
    final addr = await _reverse(pos.latitude, pos.longitude);
    await CarStorage.save(pos.latitude, pos.longitude);

    return (lat: pos.latitude, lng: pos.longitude, address: addr);
  }

  /// Carga la ubicación guardada; lanza error si no existe
  static Future<({double lat, double lng})> loadCar() async {
    final data = await CarStorage.load();
    final lat = data.lat;
    final lng = data.lng;

    if (lat == null || lng == null) {
      throw 'No has guardado la ubicación del coche aún.';
    }

    return (lat: lat, lng: lng);
  }

  /// Abre Google Maps con la dirección al coche
  static Future<void> openDirections({
    required double lat,
    required double lng,
  }) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=walking',
    );

    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      throw 'No se pudo abrir Google Maps.';
    }
  }

  /// Limpia la ubicación guardada
  static Future<void> clearSaved() => CarStorage.clear();

  /// Convierte lat/lng a dirección (opcional)
  static Future<String> _reverse(double lat, double lng) async {
    try {
      final placemarks = await geo.placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return '$lat, $lng';

      final p = placemarks.first;
      final parts = <String>[
        if (p.street != null && p.street!.isNotEmpty) p.street!,
        if (p.subLocality != null && p.subLocality!.isNotEmpty) p.subLocality!,
        if (p.locality != null && p.locality!.isNotEmpty) p.locality!,
        if (p.administrativeArea != null && p.administrativeArea!.isNotEmpty)
          p.administrativeArea!,
        if (p.country != null && p.country!.isNotEmpty) p.country!,
      ];

      return parts.isEmpty ? '$lat, $lng' : parts.join(', ');
    } catch (_) {
      return '$lat, $lng';
    }
  }
}
