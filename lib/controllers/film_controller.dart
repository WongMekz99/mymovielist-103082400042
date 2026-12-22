// Controller GetX utama untuk mengelola state reaktif daftar film berbasis SQLite (sqflite), filter, pencarian, pengurutan, dan tema.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../helpers/film_database_helper.dart';
import '../models/film.dart';
import '../utils/statistik.dart';

class FilmController extends GetxController {
  final FilmDatabaseHelper _dbHelper;

  FilmController({FilmDatabaseHelper? dbHelper})
    : _dbHelper = dbHelper ?? FilmDatabaseHelper();

  /// Daftar film reaktif utama (disinkronkan dengan SQLite `films`).
  var daftarFilm = <Film>[].obs;

  /// Status pemuatan data dari basis data lokal SQLite.
  var isLoading = false.obs;

  /// Genre aktif untuk penyaringan (string kosong berarti menampilkan semua genre).
  var filterGenre = ''.obs;

  /// Kata kunci pencarian berdasarkan judul film (Bonus X.2).
  var searchQuery = ''.obs;

  /// Opsi pengurutan aktif: 'tgl_desc', 'rating_desc', 'judul_asc' (Bonus X.4).
  var sortBy = 'tgl_desc'.obs;

  /// Status filter hanya film favorit (rating >= 8.5) menggunakan filterFavorit.
  var hanyaFavorit = false.obs;

  /// Status mode gelap aplikasi (Bonus X.3).
  var isDarkMode = false.obs;

  @override
  void onInit() {
    super.onInit();
    muatDaftarFilm();
  }

  /// Memuat seluruh data film dari database SQLite lokal.
  Future<void> muatDaftarFilm() async {
    if (kIsWeb) {
      if (daftarFilm.isEmpty) {
        _muatFallbackWeb();
      }
      return;
    }

    isLoading.value = true;
    try {
      final hasil = await _dbHelper.readItem();
      daftarFilm.assignAll(hasil);
    } finally {
      isLoading.value = false;
    }
  }

  /// Fallback data in-memory khusus jika dijalankan di browser Web (sqflite khusus Android/iOS).
  void _muatFallbackWeb() {
    daftarFilm.assignAll([
      Film(
        id: 'film-1',
        judul: 'Interstellar',
        genre: 'Sci-Fi',
        rating: 9.5,
        tglTonton: DateTime(2026, 11, 20),
        catatan: 'Visual lubang hitam dan musik Hans Zimmer benar-benar mengesankan.',
      ),
      Film(
        id: 'film-2',
        judul: 'Parasite',
        genre: 'Drama',
        rating: 9.0,
        tglTonton: DateTime(2026, 11, 28),
        catatan:
            'Alur cerita penuh kejutan dengan kritik sosial yang sangat kuat.',
      ),
      Film(
        id: 'film-3',
        judul: 'John Wick: Chapter 4',
        genre: 'Action',
        rating: 8.5,
        tglTonton: DateTime(2026, 12, 3),
        catatan: 'Koreografi aksi kelas atas dan sinematografi neon yang apik.',
      ),
      Film(
        id: 'film-4',
        judul: 'The Conjuring',
        genre: 'Horror',
        rating: 8.0,
        tglTonton: DateTime(2026, 12, 8),
        catatan: 'Atmosfer tegang konsisten dari awal hingga akhir film.',
      ),
      Film(
        id: 'film-5',
        judul: 'Agak Laen',
        genre: 'Comedy',
        rating: 8.5,
        tglTonton: DateTime(2026, 12, 12),
        catatan: 'Komedi segar dengan chemistry pemain yang natural.',
      ),
    ]);
  }

  /// Mengembalikan daftar film setelah diterapkan filter favorit, genre, pencarian judul, dan pengurutan.
  List<Film> get filmTersaring {
    final sumber = hanyaFavorit.value
        ? filterFavorit(daftarFilm, 8.5)
        : List<Film>.from(daftarFilm);
    final query = searchQuery.value.trim().toLowerCase();
    final hasil = sumber.where((film) {
      final cocokGenre =
          filterGenre.value.isEmpty || film.genre == filterGenre.value;
      final cocokJudul =
          query.isEmpty || film.judul.toLowerCase().contains(query);
      return cocokGenre && cocokJudul;
    }).toList();

    if (!hanyaFavorit.value) {
      switch (sortBy.value) {
        case 'rating_desc':
          hasil.sort((a, b) => b.rating.compareTo(a.rating));
          break;
        case 'judul_asc':
          hasil.sort(
            (a, b) => a.judul.toLowerCase().compareTo(b.judul.toLowerCase()),
          );
          break;
        case 'tgl_desc':
        default:
          hasil.sort((a, b) => b.tglTonton.compareTo(a.tglTonton));
          break;
      }
    }

    return hasil;
  }

  /// Mengembalikan maksimal 3 film terbaru berdasarkan tanggal tonton.
  List<Film> get filmTerbaru {
    final salinan = List<Film>.from(daftarFilm);
    salinan.sort((a, b) => b.tglTonton.compareTo(a.tglTonton));
    return salinan.take(3).toList();
  }

  /// Metrik statistik reaktif untuk halaman Beranda.
  int get totalFilm => daftarFilm.length;
  double get rataRating => hitungRataRating(daftarFilm);
  String get genreTop => genreTerbanyak(daftarFilm);

  /// Mencari film berdasarkan id, mengembalikan null jika tidak ditemukan.
  Film? cariFilmById(String id) {
    final index = daftarFilm.indexWhere((f) => f.id == id);
    if (index == -1) return null;
    return daftarFilm[index];
  }

  /// Menambahkan film baru ke SQLite lalu menyegarkan daftar reaktif dan menampilkan snackbar hijau.
  Future<void> tambahFilm(Film film) async {
    if (!kIsWeb) {
      await _dbHelper.addItem(film);
      final terbaru = await _dbHelper.readItem();
      daftarFilm.assignAll(terbaru);
    } else {
      daftarFilm.insert(0, film);
    }

    Get.snackbar(
      'Film Ditambahkan',
      '"${film.judul}" berhasil disimpan ke katalog MyMovieList.',
      backgroundColor: Colors.green.shade600,
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    );
  }

  /// Memperbarui data film di SQLite berdasarkan id lalu menyegarkan daftar reaktif.
  Future<void> updateFilm(Film filmBaru) async {
    if (!kIsWeb) {
      await _dbHelper.updateItem(filmBaru);
      final terbaru = await _dbHelper.readItem();
      daftarFilm.assignAll(terbaru);
    } else {
      final index = daftarFilm.indexWhere((f) => f.id == filmBaru.id);
      if (index != -1) {
        daftarFilm[index] = filmBaru;
        daftarFilm.refresh();
      }
    }

    Get.snackbar(
      'Film Diperbarui',
      'Perubahan pada "${filmBaru.judul}" berhasil disimpan.',
      backgroundColor: Colors.blue.shade700,
      colorText: Colors.white,
      icon: const Icon(Icons.edit_note, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    );
  }

  /// Menghapus film dari SQLite berdasarkan id lalu menyegarkan daftar reaktif.
  Future<void> hapusFilm(String id) async {
    final target = cariFilmById(id);
    if (target == null) return;

    if (!kIsWeb) {
      await _dbHelper.deleteItem(id);
      final terbaru = await _dbHelper.readItem();
      daftarFilm.assignAll(terbaru);
    } else {
      daftarFilm.removeWhere((f) => f.id == id);
    }

    Get.snackbar(
      'Film Dihapus',
      '"${target.judul}" telah dihapus dari katalog.',
      backgroundColor: Colors.orange.shade800,
      colorText: Colors.white,
      icon: const Icon(Icons.delete_outline, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    );
  }

  /// Memperbarui path poster film dari hasil jepretan kamera dan menyimpannya ke SQLite.
  Future<void> setPosterPath(String id, String path) async {
    final target = cariFilmById(id);
    if (target == null) return;

    final diperbarui = target.copyWith(posterPath: path);
    if (!kIsWeb) {
      await _dbHelper.updateItem(diperbarui);
      final terbaru = await _dbHelper.readItem();
      daftarFilm.assignAll(terbaru);
    } else {
      final index = daftarFilm.indexWhere((f) => f.id == id);
      if (index != -1) {
        daftarFilm[index] = diperbarui;
        daftarFilm.refresh();
      }
    }

    Get.snackbar(
      'Poster Disimpan',
      'Poster untuk "${diperbarui.judul}" berhasil diperbarui.',
      backgroundColor: Colors.deepPurple.shade600,
      colorText: Colors.white,
      icon: const Icon(Icons.photo_camera, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    );
  }

  /// Mengganti filter genre aktif (ketuk genre yang sama untuk reset ke semua).
  void gantiFilter(String genre) {
    if (filterGenre.value == genre) {
      filterGenre.value = '';
    } else {
      filterGenre.value = genre;
    }
  }

  /// Mengubah kata kunci pencarian judul film.
  void ubahPencarian(String query) {
    searchQuery.value = query;
  }

  /// Mengubah opsi pengurutan daftar film.
  void gantiUrutan(String urutan) {
    sortBy.value = urutan;
  }

  /// Mengaktifkan atau menonaktifkan filter film favorit (rating >= 8.5).
  void toggleFavorit() {
    hanyaFavorit.value = !hanyaFavorit.value;
  }

  /// Mengganti tema terang/gelap secara reaktif via GetX.
  void toggleDarkMode(bool aktif) {
    isDarkMode.value = aktif;
    Get.changeThemeMode(aktif ? ThemeMode.dark : ThemeMode.light);
  }

  /// Menampilkan notifikasi error validasi berwarna merah.
  void tampilkanErrorValidasi(String pesan) {
    Get.snackbar(
      'Validasi Gagal',
      pesan,
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    );
  }
}
