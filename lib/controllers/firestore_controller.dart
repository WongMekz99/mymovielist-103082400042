// Controller Cloud Firestore (Modul 13) untuk stream real-time serta operasi CRUD koleksi `watchlist_bersama`.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/watchlist_item.dart';

class FirestoreController extends GetxController {
  static const String collectionName = 'watchlist_bersama';

  /// Mengecek apakah Firebase sudah berhasil diinisialisasi pada perangkat.
  bool get isFirebaseInitialized => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection(collectionName);

  /// Stream real-time seluruh dokumen `watchlist_bersama` terurut berdasarkan `updatedAt` terbaru.
  Stream<List<WatchlistItem>> streamWatchlist() {
    if (!isFirebaseInitialized) {
      return Stream.error(
        'Firebase belum terinisialisasi. Pastikan google-services.json sudah ditempatkan di android/app/ dan jalankan pada Android Emulator atau perangkat fisik.',
      );
    }

    return _collection
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => WatchlistItem.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  /// Menambahkan dokumen baru ke koleksi Cloud Firestore `watchlist_bersama`.
  Future<bool> addWatchlist(WatchlistItem item) async {
    if (!isFirebaseInitialized) {
      _showError('Firebase belum siap pada perangkat ini.');
      return false;
    }

    try {
      await _collection.add(item.toMap());
      _showSuccess(
        'Watchlist Ditambahkan',
        '"${item.judulFilm}" berhasil disimpan ke Cloud Firestore.',
        Colors.green.shade600,
      );
      return true;
    } catch (e) {
      _showError('Gagal menambah data ke Firestore: $e');
      return false;
    }
  }

  /// Memperbarui dokumen di Cloud Firestore berdasarkan ID dokumen.
  Future<bool> updateWatchlist(WatchlistItem item) async {
    if (!isFirebaseInitialized) {
      _showError('Firebase belum siap pada perangkat ini.');
      return false;
    }

    try {
      await _collection.doc(item.id).update(item.toMap());
      _showSuccess(
        'Watchlist Diperbarui',
        'Perubahan pada "${item.judulFilm}" tersinkron ke Firestore.',
        Colors.blue.shade700,
      );
      return true;
    } catch (e) {
      _showError('Gagal memperbarui data Firestore: $e');
      return false;
    }
  }

  /// Menghapus dokumen dari Cloud Firestore berdasarkan ID dokumen.
  Future<bool> deleteWatchlist(String id, String judul) async {
    if (!isFirebaseInitialized) {
      _showError('Firebase belum siap pada perangkat ini.');
      return false;
    }

    try {
      await _collection.doc(id).delete();
      _showSuccess(
        'Watchlist Dihapus',
        '"$judul" telah dihapus dari Cloud Firestore.',
        Colors.orange.shade800,
      );
      return true;
    } catch (e) {
      _showError('Gagal menghapus data Firestore: $e');
      return false;
    }
  }

  void _showSuccess(String title, String message, Color bg) {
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
    Get.snackbar(
      'Kesalahan Firestore',
      message,
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 3),
    );
  }
}
