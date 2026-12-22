// Helper reverse geocoding menggunakan Nominatim OpenStreetMap untuk mengambil alamat dari latitude & longitude.

import 'dart:convert';

import 'package:http/http.dart' as http;

class GeocodingHelper {
  /// Mengambil alamat (display_name) dari koordinat latitude & longitude via Nominatim OpenStreetMap.
  static Future<String> getAddressFromLatLng(
    double latitude,
    double longitude, {
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'json',
        'lat': latitude.toString(),
        'lon': longitude.toString(),
        'accept-language': 'id',
      });

      final response = await httpClient
          .get(
            uri,
            headers: {'User-Agent': 'MyMovieListApp/1.0 (student-project-ppb)'},
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final displayName = decoded['display_name']?.toString().trim();
        if (displayName != null && displayName.isNotEmpty) {
          return displayName;
        }
      }
    } catch (_) {
      // Fallback ke format koordinat jika offline atau layanan Nominatim tidak terjangkau.
    } finally {
      if (shouldClose) {
        httpClient.close();
      }
    }

    return 'Koordinat (${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)})';
  }
}
