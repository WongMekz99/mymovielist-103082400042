// Unit test untuk fungsi statistik pada lib/utils/statistik.dart.

import 'package:flutter_test/flutter_test.dart';
import 'package:mymovielist/models/film.dart';
import 'package:mymovielist/utils/statistik.dart';

void main() {
  final sampelFilm = [
    Film(
      id: '1',
      judul: 'Interstellar',
      genre: 'Sci-Fi',
      rating: 9.5,
      tglTonton: DateTime(2026, 10, 1),
      catatan: 'Visual luar angkasa luar biasa',
    ),
    Film(
      id: '2',
      judul: 'Inception',
      genre: 'Sci-Fi',
      rating: 8.8,
      tglTonton: DateTime(2026, 10, 5),
      catatan: 'Plot berlapis dan penuh kejutan',
    ),
    Film(
      id: '3',
      judul: 'Parasite',
      genre: 'Drama',
      rating: 9.0,
      tglTonton: DateTime(2026, 10, 10),
      catatan: 'Satir sosial yang sangat tajam',
    ),
    Film(
      id: '4',
      judul: 'The Hangover',
      genre: 'Comedy',
      rating: 7.2,
      tglTonton: DateTime(2026, 10, 12),
      catatan: 'Komedi ringan dan menghibur',
    ),
  ];

  group('Pengujian fungsi statistik Film', () {
    test('hitungRataRating mengembalikan 0.0 untuk list kosong', () {
      expect(hitungRataRating([]), 0.0);
    });

    test('hitungRataRating menghitung rata-rata dibulatkan 2 desimal', () {
      final listPembulatan = [
        sampelFilm[0], // 9.5
        sampelFilm[1], // 8.8
        sampelFilm[2], // 9.0
      ];
      // (9.5 + 8.8 + 9.0) / 3 = 27.3 / 3 = 9.1
      expect(hitungRataRating(listPembulatan), 9.1);

      final listDesimalPanjang = [
        sampelFilm[0], // 9.5
        sampelFilm[3], // 7.2
        Film(
          id: '5',
          judul: 'Dune',
          genre: 'Sci-Fi',
          rating: 8.5,
          tglTonton: DateTime(2026, 11, 1),
          catatan: 'Epik',
        ),
      ];
      // (9.5 + 7.2 + 8.5) / 3 = 25.2 / 3 = 8.4 -> coba kombinasi 2 desimal
      expect(hitungRataRating(listDesimalPanjang), 8.4);

      final listTigaDesimal = [
        Film(
          id: 'a',
          judul: 'A',
          genre: 'Action',
          rating: 8.0,
          tglTonton: DateTime(2026, 1, 1),
          catatan: '',
        ),
        Film(
          id: 'b',
          judul: 'B',
          genre: 'Action',
          rating: 8.0,
          tglTonton: DateTime(2026, 1, 2),
          catatan: '',
        ),
        Film(
          id: 'c',
          judul: 'C',
          genre: 'Action',
          rating: 9.0,
          tglTonton: DateTime(2026, 1, 3),
          catatan: '',
        ),
      ];
      // 25 / 3 = 8.3333... -> 8.33
      expect(hitungRataRating(listTigaDesimal), 8.33);
    });

    test('genreTerbanyak mengembalikan "Belum ada" untuk list kosong', () {
      expect(genreTerbanyak([]), 'Belum ada');
    });

    test('genreTerbanyak mengembalikan genre dengan kemunculan terbanyak', () {
      expect(genreTerbanyak(sampelFilm), 'Sci-Fi');
    });

    test('filterFavorit menyaring rating >= minRating dan urut descending', () {
      final favorit = filterFavorit(sampelFilm, 8.8);
      expect(favorit.length, 3);
      expect(favorit[0].judul, 'Interstellar'); // 9.5
      expect(favorit[1].judul, 'Parasite'); // 9.0
      expect(favorit[2].judul, 'Inception'); // 8.8
    });

    test(
      'filterFavorit mengembalikan list kosong jika tidak ada yang memenuhi',
      () {
        final favorit = filterFavorit(sampelFilm, 9.8);
        expect(favorit, isEmpty);
      },
    );
  });
}
