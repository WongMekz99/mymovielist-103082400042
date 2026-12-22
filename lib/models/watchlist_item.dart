// Model data WatchlistItem untuk koleksi Cloud Firestore `watchlist_bersama` pada Modul 13 (berbeda dengan SQLite Soal 1).

import 'package:cloud_firestore/cloud_firestore.dart';

/// Daftar pilihan prioritas tontonan untuk Watchlist Bersama.
const List<String> daftarPrioritasWatchlist = ['Tinggi', 'Sedang', 'Rendah'];

class WatchlistItem {
  final String id;
  final String judulFilm;
  final String genre;
  final String diusulkanOleh;
  final String prioritas; // Tinggi, Sedang, Rendah
  final String catatan;
  final DateTime updatedAt;

  const WatchlistItem({
    required this.id,
    required this.judulFilm,
    required this.genre,
    required this.diusulkanOleh,
    required this.prioritas,
    required this.catatan,
    required this.updatedAt,
  });

  /// Membuat salinan WatchlistItem dengan perubahan field tertentu.
  WatchlistItem copyWith({
    String? id,
    String? judulFilm,
    String? genre,
    String? diusulkanOleh,
    String? prioritas,
    String? catatan,
    DateTime? updatedAt,
  }) {
    return WatchlistItem(
      id: id ?? this.id,
      judulFilm: judulFilm ?? this.judulFilm,
      genre: genre ?? this.genre,
      diusulkanOleh: diusulkanOleh ?? this.diusulkanOleh,
      prioritas: prioritas ?? this.prioritas,
      catatan: catatan ?? this.catatan,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Membangun WatchlistItem dari dokumen Cloud Firestore.
  factory WatchlistItem.fromFirestore(String id, Map<String, dynamic> map) {
    final rawUpdated = map['updatedAt'];
    DateTime parsedTime;
    if (rawUpdated is Timestamp) {
      parsedTime = rawUpdated.toDate();
    } else if (rawUpdated is String) {
      parsedTime = DateTime.tryParse(rawUpdated) ?? DateTime.now();
    } else {
      parsedTime = DateTime.now();
    }

    return WatchlistItem(
      id: id,
      judulFilm: (map['judulFilm'] ?? '').toString(),
      genre: (map['genre'] ?? 'Action').toString(),
      diusulkanOleh: (map['diusulkanOleh'] ?? '').toString(),
      prioritas: (map['prioritas'] ?? 'Sedang').toString(),
      catatan: (map['catatan'] ?? '').toString(),
      updatedAt: parsedTime,
    );
  }

  /// Mengonversi WatchlistItem ke Map untuk disimpan pada Cloud Firestore.
  Map<String, dynamic> toMap() {
    return {
      'judulFilm': judulFilm,
      'genre': genre,
      'diusulkanOleh': diusulkanOleh,
      'prioritas': prioritas,
      'catatan': catatan,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
