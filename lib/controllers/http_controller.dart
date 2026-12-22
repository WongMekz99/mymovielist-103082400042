// HttpController (GetX) untuk operasi CRUD REST API mockapi.io dengan penanganan loading, error, empty state, dan validasi status 2xx.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../models/rekomendasi_film.dart';

class HttpController extends GetxController {
  static const String defaultBaseUrl =
      'https://6b2a10bf9778255df63440e9.mockapi.io/rekomendasi';

  final String baseUrl;
  final http.Client _client;
  final bool showFeedback;

  HttpController({
    this.baseUrl = defaultBaseUrl,
    http.Client? client,
    this.showFeedback = true,
  }) : _client = client ?? http.Client();

  /// Daftar rekomendasi film dari REST API.
  var daftarRekomendasi = <RekomendasiFilm>[].obs;

  /// Kondisi memuat (loading) saat request ke server berlangsung.
  var isLoading = false.obs;

  /// Pesan galat (error) jika permintaan gagal atau kode status di luar 2xx.
  var errorMessage = ''.obs;

  /// Memastikan hanya respons HTTP 2xx yang dianggap berhasil.
  bool _isSuccessStatus(int statusCode) =>
      statusCode >= 200 && statusCode < 300;

  @override
  void onInit() {
    super.onInit();
    fetchAll();
  }

  @override
  void onClose() {
    _client.close();
    super.onClose();
  }

  /// Mengambil seluruh data rekomendasi film (GET).
  Future<bool> fetchAll() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await _client.get(Uri.parse(baseUrl));
      if (!_isSuccessStatus(response.statusCode)) {
        final msg =
            'Gagal memuat data (HTTP ${response.statusCode}). Silakan coba lagi.';
        errorMessage.value = msg;
        _showError(msg);
        return false;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        const msg = 'Format respons API tidak valid.';
        errorMessage.value = msg;
        _showError(msg);
        return false;
      }

      final items = decoded
          .map((e) => RekomendasiFilm.fromJson(e as Map<String, dynamic>))
          .toList();
      daftarRekomendasi.assignAll(items);
      return true;
    } catch (e) {
      final msg = 'Terjadi kesalahan jaringan: $e';
      errorMessage.value = msg;
      _showError(msg);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Menambahkan data rekomendasi film baru ke REST API (POST).
  Future<bool> addRekomendasi(RekomendasiFilm item) async {
    isLoading.value = true;
    try {
      final response = await _client.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(item.toJson()),
      );

      if (!_isSuccessStatus(response.statusCode)) {
        _showError('Gagal menambah rekomendasi (HTTP ${response.statusCode}).');
        return false;
      }

      final created = RekomendasiFilm.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
      daftarRekomendasi.insert(0, created);
      errorMessage.value = '';
      _showSuccess(
        'Rekomendasi Ditambahkan',
        '"${created.judul}" berhasil dikirim ke server.',
        Colors.green.shade600,
      );
      return true;
    } catch (e) {
      _showError('Gagal menambah data: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Memperbarui data rekomendasi film berdasarkan ID pada REST API (PUT).
  Future<bool> updateRekomendasi(RekomendasiFilm item) async {
    isLoading.value = true;
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/${item.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(item.toJson()),
      );

      if (!_isSuccessStatus(response.statusCode)) {
        _showError(
          'Gagal memperbarui rekomendasi (HTTP ${response.statusCode}).',
        );
        return false;
      }

      final updated = RekomendasiFilm.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
      final idx = daftarRekomendasi.indexWhere((e) => e.id == updated.id);
      if (idx != -1) {
        daftarRekomendasi[idx] = updated;
        daftarRekomendasi.refresh();
      }
      _showSuccess(
        'Rekomendasi Diperbarui',
        'Perubahan pada "${updated.judul}" berhasil disimpan.',
        Colors.blue.shade700,
      );
      return true;
    } catch (e) {
      _showError('Gagal memperbarui data: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Menghapus data rekomendasi film berdasarkan ID pada REST API (DELETE).
  Future<bool> deleteRekomendasi(String id) async {
    isLoading.value = true;
    try {
      final response = await _client.delete(Uri.parse('$baseUrl/$id'));
      if (!_isSuccessStatus(response.statusCode)) {
        _showError(
          'Gagal menghapus rekomendasi (HTTP ${response.statusCode}).',
        );
        return false;
      }

      daftarRekomendasi.removeWhere((e) => e.id == id);
      _showSuccess(
        'Rekomendasi Dihapus',
        'Data rekomendasi berhasil dihapus dari server.',
        Colors.orange.shade800,
      );
      return true;
    } catch (e) {
      _showError('Gagal menghapus data: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  void _showSuccess(String title, String message, Color bg) {
    if (!showFeedback) return;
    Get.snackbar(
      title,
      message,
      backgroundColor: bg,
      colorText: Colors.white,
      icon: const Icon(Icons.cloud_done_rounded, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    );
  }

  void _showError(String message) {
    if (!showFeedback) return;
    Get.snackbar(
      'Permintaan API Gagal',
      message,
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
      icon: const Icon(Icons.cloud_off_rounded, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 3),
    );
  }
}
