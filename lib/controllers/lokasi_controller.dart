// Controller GetX untuk mengelola daftar Lokasi Bioskop / Tempat Nonton (Modul 14) yang tersimpan permanen di SQLite.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../helpers/film_database_helper.dart';
import '../models/lokasi_nonton.dart';

class LokasiController extends GetxController {
  final FilmDatabaseHelper _dbHelper;

  LokasiController({FilmDatabaseHelper? dbHelper})
    : _dbHelper = dbHelper ?? FilmDatabaseHelper();

  /// Daftar lokasi nonton reaktif yang disinkronkan dengan tabel SQLite `lokasi_nonton`.
  var daftarLokasi = <LokasiNonton>[].obs;

  /// Status pemuatan data lokasi dari SQLite.
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    muatDaftarLokasi();
  }

  /// Memuat seluruh lokasi nonton dari SQLite.
  Future<void> muatDaftarLokasi() async {
    if (kIsWeb) return;
    isLoading.value = true;
    try {
      final items = await _dbHelper.readLokasi();
      daftarLokasi.assignAll(items);
    } finally {
      isLoading.value = false;
    }
  }

  /// Menambahkan lokasi nonton baru hasil pilihan peta ke SQLite lalu menyegarkan ListView.
  Future<void> tambahLokasi(LokasiNonton lokasi) async {
    if (!kIsWeb) {
      await _dbHelper.addLokasi(lokasi);
      final terbaru = await _dbHelper.readLokasi();
      daftarLokasi.assignAll(terbaru);
    } else {
      daftarLokasi.insert(0, lokasi);
    }

    Get.snackbar(
      'Lokasi Ditambahkan',
      '"${lokasi.namaTempat}" berhasil disimpan untuk ${lokasi.filmJudul}.',
      backgroundColor: Colors.green.shade600,
      colorText: Colors.white,
      icon: const Icon(Icons.location_on_rounded, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    );
  }

  /// Menghapus lokasi nonton berdasarkan ID dari SQLite.
  Future<void> hapusLokasi(String id, String namaTempat) async {
    if (!kIsWeb) {
      await _dbHelper.deleteLokasi(id);
      final terbaru = await _dbHelper.readLokasi();
      daftarLokasi.assignAll(terbaru);
    } else {
      daftarLokasi.removeWhere((item) => item.id == id);
    }

    Get.snackbar(
      'Lokasi Dihapus',
      '"$namaTempat" telah dihapus dari daftar lokasi.',
      backgroundColor: Colors.orange.shade800,
      colorText: Colors.white,
      icon: const Icon(Icons.delete_outline, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    );
  }
}
