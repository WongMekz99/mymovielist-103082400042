// Unit test model WatchlistItem untuk serialisasi Cloud Firestore (Modul 13).

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mymovielist/models/watchlist_item.dart';

void main() {
  group('Pengujian model WatchlistItem (Firestore)', () {
    test('toMap dan fromFirestore melakukan serialisasi data dengan benar', () {
      final waktu = DateTime(2026, 12, 22, 17, 30);
      final item = WatchlistItem(
        id: 'doc-1',
        judulFilm: 'Spider-Man: Beyond the Spider-Verse',
        genre: 'Action',
        diusulkanOleh: 'Veryandra',
        prioritas: 'Tinggi',
        catatan: 'Nonton bareng akhir pekan',
        updatedAt: waktu,
      );

      final map = item.toMap();
      expect(map['judulFilm'], 'Spider-Man: Beyond the Spider-Verse');
      expect(map['genre'], 'Action');
      expect(map['diusulkanOleh'], 'Veryandra');
      expect(map['prioritas'], 'Tinggi');
      expect(map['updatedAt'], isA<Timestamp>());

      final hasil = WatchlistItem.fromFirestore('doc-1', map);
      expect(hasil.id, 'doc-1');
      expect(hasil.judulFilm, item.judulFilm);
      expect(hasil.prioritas, 'Tinggi');
      expect(hasil.updatedAt, waktu);
    });

    test('copyWith hanya mengubah field yang ditentukan', () {
      final awal = WatchlistItem(
        id: 'doc-2',
        judulFilm: 'The Batman 2',
        genre: 'Action',
        diusulkanOleh: 'Budi',
        prioritas: 'Sedang',
        catatan: 'Menunggu rilis',
        updatedAt: DateTime(2026, 12, 20),
      );

      final baru = awal.copyWith(prioritas: 'Tinggi', catatan: 'Wajib IMAX');
      expect(baru.id, 'doc-2');
      expect(baru.judulFilm, 'The Batman 2');
      expect(baru.prioritas, 'Tinggi');
      expect(baru.catatan, 'Wajib IMAX');
    });
  });
}
