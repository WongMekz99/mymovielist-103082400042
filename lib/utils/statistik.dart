// Utilitas statistik dan format helper untuk mengolah daftar Film di MyMovieList.

import '../models/film.dart';

/// Daftar pilihan genre standar aplikasi MyMovieList.
const List<String> daftarGenreFilm = [
  'Action',
  'Drama',
  'Comedy',
  'Horror',
  'Sci-Fi',
];

/// Menghitung rata-rata rating dari daftar film.
/// Mengembalikan 0.0 untuk list kosong, dibulatkan hingga 2 angka desimal.
double hitungRataRating(List<Film> daftarFilm) {
  if (daftarFilm.isEmpty) {
    return 0.0;
  }

  final totalRating = daftarFilm.fold<double>(
    0.0,
    (total, film) => total + film.rating,
  );
  final rataRata = totalRating / daftarFilm.length;
  return double.parse(rataRata.toStringAsFixed(2));
}

/// Menentukan nama genre yang paling sering muncul menggunakan Map.
/// Mengembalikan "Belum ada" jika daftar film kosong.
String genreTerbanyak(List<Film> daftarFilm) {
  if (daftarFilm.isEmpty) {
    return 'Belum ada';
  }

  final Map<String, int> frekuensiGenre = {};
  for (final film in daftarFilm) {
    frekuensiGenre[film.genre] = (frekuensiGenre[film.genre] ?? 0) + 1;
  }

  String topGenre = frekuensiGenre.keys.first;
  int maxJumlah = frekuensiGenre[topGenre]!;

  frekuensiGenre.forEach((genre, jumlah) {
    if (jumlah > maxJumlah) {
      topGenre = genre;
      maxJumlah = jumlah;
    }
  });

  return topGenre;
}

/// Menyaring film dengan rating >= [minRating] menggunakan .where()
/// dan mengurutkannya secara descending berdasarkan rating.
List<Film> filterFavorit(List<Film> daftarFilm, double minRating) {
  final hasil = daftarFilm.where((film) => film.rating >= minRating).toList();
  hasil.sort((a, b) => b.rating.compareTo(a.rating));
  return hasil;
}

/// Memformat DateTime menjadi format ringkas berbahasa Indonesia (contoh: 14 Des 2026).
String formatTanggal(DateTime tanggal) {
  const bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
}
