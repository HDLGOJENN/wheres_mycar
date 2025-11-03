import 'package:shared_preferences/shared_preferences.dart';

class CarStorage {
  static const _kLat = 'car_lat';
  static const _kLng = 'car_lng';

  static Future<void> save(double lat, double lng) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setDouble(_kLat, lat);
    await sp.setDouble(_kLng, lng);
  }

  static Future<({double? lat, double? lng})> load() async {
    final sp = await SharedPreferences.getInstance();
    return (lat: sp.getDouble(_kLat), lng: sp.getDouble(_kLng));
  }

  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kLat);
    await sp.remove(_kLng);
  }
}
