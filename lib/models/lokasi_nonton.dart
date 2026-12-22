// Model data LokasiNonton (Modul 14 - OpenStreetMap) yang terhubung dengan film dan tersimpan di SQLite.

class LokasiNonton {
  final String id;
  final String? filmId;
  final String filmJudul;
  final String namaTempat;
  final String address;
  final double latitude;
  final double longitude;
  final DateTime createdAt;

  const LokasiNonton({
    required this.id,
    this.filmId,
    required this.filmJudul,
    required this.namaTempat,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
  });

  /// Mengonversi objek LokasiNonton ke Map untuk disimpan ke tabel SQLite `lokasi_nonton`.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'film_id': filmId,
      'film_judul': filmJudul,
      'nama_tempat': namaTempat,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Membangun objek LokasiNonton dari baris Map hasil query SQLite `lokasi_nonton`.
  factory LokasiNonton.fromMap(Map<String, dynamic> map) {
    return LokasiNonton(
      id: map['id'] as String,
      filmId: map['film_id'] as String?,
      filmJudul: (map['film_judul'] as String?) ?? 'Umum',
      namaTempat: (map['nama_tempat'] as String?) ?? 'Lokasi Nonton',
      address: (map['address'] as String?) ?? '',
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
