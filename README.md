# MyMovieList — Katalog Film Pribadi (UTS & UAS PPB)

Aplikasi mobile berbasis Flutter untuk mencatat katalog film pribadi, menemukan rekomendasi film dari REST API, menyusun watchlist bersama secara real-time di Cloud Firestore, serta menandai lokasi bioskop/tempat menonton melalui OpenStreetMap.

## Identitas Mahasiswa

| Item | Keterangan |
| :--- | :--- |
| **Nama Lengkap** | Veryandra Putra Peztaria |
| **NIM** | 103082400042 |
| **Kelas** | SE-07-02 |
| **Mata Kuliah** | Pemrograman Perangkat Bergerak (PPB) — UTS & UAS |
| **Repository** | `https://github.com/WongMekz99/mymovielist-103082400042` |

## Deskripsi Aplikasi UTS dan Fitur Tambahan UAS

### Fitur Dasar UTS (Modul 3–10)
- **Model & Statistik Dart**: Class `Film` dan fungsi `hitungRataRating`, `genreTerbanyak`, serta `filterFavorit` yang teruji pada `test/statistik_test.dart`.
- **UI Multi-Page & GetX**: Navigasi tab dengan `IndexedStack`, Beranda (`Stack` gradient header + kartu statistik reaktif `Obx` + 3 film terbaru), Daftar Film (search bar, filter genre, chip `Favorit (≥ 8.5)`, opsi pengurutan, empty state), Detail Film (`Hero` animation), Edit Film, serta Profil (4 `TextField` ber-icon prefix + toggle Dark Mode).
- **Integrasi Kamera**: `KameraFilmPage` untuk preview kamera belakang/depan, switch kamera tanpa restart, capture dengan thumbnail `60x60`, dan `ModalBottomSheet` pratinjau untuk menyimpan poster film.

### Fitur Lanjutan UAS (Modul 11–14)
1. **Soal 1 — SQLite (`sqflite`)**: Persistensi data utama **Katalog Film (`films`)** pada basis data lokal `mymovielist.db` lengkap dengan tombol **Edit** (`ModalBottomSheet` pre-filled) dan **Delete** (dialog konfirmasi) pada tiap card.
2. **Soal 2 — HTTP (`http` + `mockapi.io`)**: Tab **API (Rekomendasi Film)** terhubung ke REST API `mockapi.io` dengan operasi CRUD lengkap, validasi ketat kode status `2xx`, serta penanganan tampilan **loading**, **error**, dan **data kosong**.
3. **Soal 3 — Firebase (`cloud_firestore`)**: Tab **Watchlist Bersama** real-time menggunakan `StreamBuilder` pada koleksi Cloud Firestore `watchlist_bersama` dengan `ModalBottomSheet` pre-filled untuk Edit dan dialog konfirmasi untuk Hapus.
4. **Soal 4 — Maps & Place (`flutter_map` + OpenStreetMap)**: Halaman **Lokasi Bioskop & Tempat Nonton** dengan peta OpenStreetMap, tampilan seluruh marker tersimpan, pengambilan `address`/`latitude`/`longitude` via Nominatim, pengembalian data lewat `Navigator.pop`, serta penyimpanan persisten pada SQLite (`lokasi_nonton`) yang terhubung ke data film.

## Implementasi UAS per Soal (Modul 11–14)

### Soal 1 — Modul 11: Data Storage Part 1 (SQLite)

Data utama katalog film disimpan secara lokal pada database `mymovielist.db` dalam tabel `films` (`id`, `judul`, `genre`, `rating`, `tgl_tonton`, `catatan`, `poster_path`) melalui `FilmDatabaseHelper` (`lib/helpers/film_database_helper.dart`) yang menyediakan 6 fungsi wajib: `db()`, `createTable()`, `addItem()`, `readItem()`, `updateItem()`, dan `deleteItem()`.

```dart
Future<int> updateItem(Film film) async {
  final database = await db();
  return database.update(
    tableName,
    film.toMap(),
    where: 'id = ?',
    whereArgs: [film.id],
  );
}

Future<int> deleteItem(String id) async {
  final database = await db();
  return database.delete(tableName, where: 'id = ?', whereArgs: [id]);
}
```

Pada halaman **Daftar Film** (`lib/pages/film_list_page.dart`), formulir Tambah dan Edit memakai widget reusable yang sama (`FilmFormSheet` di `lib/widgets/film_form_sheet.dart`) dalam `ModalBottomSheet`. Setiap perubahan langsung memperbarui SQLite dan `ListView` via `Obx`, serta tetap tersimpan setelah aplikasi ditutup dan dibuka kembali.

> **Tangkapan Layar Soal 1 (SQLite & ModalBottomSheet CRUD):**
> ![Soal 1 SQLite](docs/screenshots/uas_01_sqlite.png)

### Soal 2 — Modul 12: Data Storage Part 2 (HTTP `mockapi.io`)

Fitur **Rekomendasi Film** berkomunikasi dengan REST API `https://6b2a10bf9778255df63440e9.mockapi.io/rekomendasi` melalui `HttpController` (`lib/controllers/http_controller.dart`) dengan operasi `GET` (`fetchAll`), `POST` (`addRekomendasi`), `PUT` (`updateRekomendasi`), dan `DELETE` (`deleteRekomendasi`). Setiap respons diverifikasi hanya berhasil pada status `2xx`.

```dart
bool _isSuccessStatus(int statusCode) =>
    statusCode >= 200 && statusCode < 300;

final response = await _client.get(Uri.parse(baseUrl));
if (!_isSuccessStatus(response.statusCode)) {
  final msg = 'Gagal memuat data (HTTP ${response.statusCode}). Silakan coba lagi.';
  errorMessage.value = msg;
  _showError(msg);
  return false;
}
```

Halaman `RekomendasiPage` (`lib/pages/rekomendasi_page.dart`) menampilkan kondisi **loading** (`CircularProgressIndicator`), **error** (beserta tombol *Coba Lagi*), **data kosong**, dan daftar rekomendasi dalam `ListView` lengkap dengan form `TextField` tambah/edit serta konfirmasi hapus.

> **Tangkapan Layar Soal 2 (HTTP mockapi.io):**
> ![Soal 2 HTTP](docs/screenshots/uas_02_http.png)

### Soal 3 — Modul 13: Firebase (Cloud Firestore)

Fitur **Watchlist Bersama** menggunakan Cloud Firestore pada koleksi `watchlist_bersama` (`judulFilm`, `genre`, `diusulkanOleh`, `prioritas`, `catatan`, `updatedAt`) melalui `FirestoreController` (`lib/controllers/firestore_controller.dart`).

```dart
Stream<List<WatchlistItem>> streamWatchlist() {
  return _collection
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => WatchlistItem.fromFirestore(doc.id, doc.data()))
            .toList(),
      );
}
```

Halaman `WatchlistPage` (`lib/pages/watchlist_page.dart`) menggunakan `StreamBuilder<List<WatchlistItem>>` sehingga setiap penambahan, perubahan, atau penghapusan pada Firestore langsung tampil secara real-time tanpa reload manual. Fitur edit memakai `ModalBottomSheet` pre-filled dan hapus memakai dialog konfirmasi. Berkas `google-services.json` tidak diunggah ke repositori dan telah diamankan pada `.gitignore`.

> **Tangkapan Layar Soal 3 (Firebase Firestore Real-time di Emulator/Android):**
> ![Soal 3 Firebase](docs/screenshots/uas_03_firebase.png)

### Soal 4 — Modul 14: Maps & Place (OpenStreetMap)

Fitur **Lokasi Bioskop & Tempat Nonton** terdiri dari halaman utama `LokasiBioskopPage` (`ListView` + FAB) dan halaman kedua `PilihLokasiMapPage` berbasis `flutter_map` (OpenStreetMap). Peta menampilkan seluruh marker lokasi yang sudah tersimpan; saat pengguna mengetuk titik baru, `GeocodingHelper` mengambil `address` dari Nominatim OSM dan mengembalikan `address`, `latitude`, `longitude`, serta film terkait melalui `Navigator.pop`.

```dart
Navigator.pop(context, <String, dynamic>{
  'namaTempat': namaTempat,
  'address': _selectedAddress,
  'latitude': point.latitude,
  'longitude': point.longitude,
  'filmId': _selectedFilmId,
  'filmJudul': _selectedFilmJudul,
});
```

Data lokasi yang dikembalikan ditambahkan ke `ListView` dan disimpan permanen pada tabel SQLite `lokasi_nonton` (`mymovielist.db` versi 2) sehingga tetap tersedia setelah aplikasi ditutup.

> **Tangkapan Layar Soal 4 (OpenStreetMap & Daftar Lokasi):**
> ![Soal 4 Maps](docs/screenshots/uas_04_maps.png)

## Justifikasi Pembagian Penyimpanan Data

| Media Penyimpanan | Data yang Disimpan | Alasan Pemilihan Arsitektur |
| :--- | :--- | :--- |
| **SQLite (`sqflite`)** | **Katalog Film Pribadi (`films`)** & **Lokasi Bioskop (`lokasi_nonton`)** | Data bersifat personal milik pengguna perangkat, sering diakses untuk statistik/pencarian/filter, dan harus tetap cepat serta dapat digunakan **tanpa koneksi internet (offline-first)**. Relasi lokasi bioskop ke film juga terjaga lokal secara konsisten. |
| **REST API (`mockapi.io`)** | **Rekomendasi Film (`rekomendasi`)** | Merepresentasikan data eksternal dari layanan backend/server pihak ketiga yang diambil secara *request-response* (HTTP `GET`/`POST`/`PUT`/`DELETE`) dan tidak membutuhkan pembaruan *push* real-time terus-menerus. |
| **Cloud Firestore (Firebase)** | **Watchlist Bersama (`watchlist_bersama`)** | Berbeda dengan katalog tontonan pribadi di SQLite, *Watchlist Bersama* ditujukan untuk daftar rencana nonton kolaboratif lintas pengguna/perangkat. Penyimpanan di Cloud Firestore dengan `StreamBuilder` memungkinkan setiap usulan atau perubahan prioritas langsung tersinkronisasi **real-time** di semua perangkat. |

## Kendala yang Dihadapi dan Solusinya

1. **Konflik Versi NDK Android Lokal saat Build**: Gradle meminta versi NDK default yang belum terpasang lengkap di SDK lokal. **Solusi**: Mengarahkan `ndkVersion` pada `android/app/build.gradle.kts` ke versi NDK yang sudah terpasang lengkap.
2. **Kompatibilitas `Image.file` pada Flutter Web saat Uji Kamera**: Di browser Web, `takePicture()` mengembalikan `blob:` URL sehingga `Image.file` memicu assertion error. **Solusi**: Membuat helper `buildGambarDariPath()` yang memilih `Image.network` saat `kIsWeb` dan `Image.file` pada Android/iOS.
3. **Keamanan Berkas Konfigurasi Firebase (`google-services.json` & `.env`)**: Berkas sensitif tidak boleh terunggah ke repositori publik. **Solusi**: Menambahkan pola `**/google-services.json`, `**/GoogleService-Info.plist`, dan `.env` ke `.gitignore` serta memverifikasinya dengan `git check-ignore` sebelum integrasi.
4. **Migrasi Skema SQLite untuk Data Lokasi (Soal 4)**: Database `mymovielist.db` sebelumnya hanya memiliki tabel `films` (versi 1). **Solusi**: Menaikkan versi database ke `version: 2` dan menambahkan handler `onUpgrade` agar tabel `lokasi_nonton` otomatis dibuat tanpa menghapus data film yang sudah ada.
5. **Pengujian Otomatis SQLite & HTTP di Lingkungan CI/Windows**: `sqflite` native tidak berjalan langsung di VM test biasa dan pengujian HTTP tidak boleh bergantung pada jaringan luar. **Solusi**: Menggunakan `sqflite_common_ffi` untuk menguji CRUD & persistensi SQLite, serta menginjeksi `MockClient` (`package:http/testing.dart`) untuk menguji respons `2xx` dan galat non-`2xx`.

## Dokumentasi Tangkapan Layar UTS

| Beranda | Daftar Film & Filter Favorit | Dialog Tambah Film |
| :---: | :---: | :---: |
| ![Beranda](docs/screenshots/01_beranda.png) | ![Daftar Film](docs/screenshots/02_daftar_film.png) | ![Tambah Film](docs/screenshots/03_tambah_film.png) |

| Detail Film | Edit Film | Kamera Poster | Pratinjau Foto | Profil (Light) | Profil (Dark) |
| :---: | :---: | :---: | :---: | :---: | :---: |
| ![Detail Film](docs/screenshots/04_detail_film.png) | ![Edit Film](docs/screenshots/05_edit_film.png) | ![Kamera Poster](docs/screenshots/08_kamera.png) | ![Pratinjau Foto](docs/screenshots/09_kamera_preview.png) | ![Profil Light](docs/screenshots/06_profil.png) | ![Profil Dark](docs/screenshots/07_profil_dark.png) |

## Struktur Folder

```text
lib/
├── main.dart
├── models/
│   ├── film.dart
│   ├── lokasi_nonton.dart
│   ├── rekomendasi_film.dart
│   └── watchlist_item.dart
├── helpers/
│   └── film_database_helper.dart
├── controllers/
│   ├── film_controller.dart
│   ├── firestore_controller.dart
│   ├── http_controller.dart
│   └── lokasi_controller.dart
├── pages/
│   ├── home_page.dart
│   ├── beranda_page.dart
│   ├── film_list_page.dart
│   ├── film_detail_page.dart
│   ├── film_edit_page.dart
│   ├── kamera_page.dart
│   ├── lokasi_bioskop_page.dart
│   ├── pilih_lokasi_map_page.dart
│   ├── profil_page.dart
│   ├── rekomendasi_page.dart
│   └── watchlist_page.dart
├── utils/
│   ├── geocoding_helper.dart
│   └── statistik.dart
└── widgets/
    ├── chip_filter.dart
    ├── film_form_sheet.dart
    └── kartu_film.dart
test/
├── film_database_helper_test.dart
├── http_controller_test.dart
├── statistik_test.dart
└── watchlist_item_test.dart
```

## Cara Menjalankan Aplikasi

1. Clone repository:
   ```bash
   git clone https://github.com/WongMekz99/mymovielist-103082400042.git
   cd mymovielist-103082400042
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. **Setup Firebase Lokal (untuk Soal 3 — Cloud Firestore)**:
   - Buat project di Firebase Console, aktifkan Cloud Firestore, lalu daftarkan aplikasi Android dengan package name `com.veryandra.mymovielist.mymovielist`.
   - Letakkan berkas `google-services.json` hasil unduhan pada `android/app/google-services.json` (berkas otomatis diabaikan oleh `.gitignore`).
4. Verifikasi analisis kode & seluruh unit test (17 test):
   ```bash
   flutter analyze
   flutter test
   ```
5. Jalankan aplikasi di **Android Emulator** atau **perangkat fisik Android**:
   ```bash
   flutter run
   ```

## Referensi

- Dokumentasi Resmi Flutter & Dart: `https://docs.flutter.dev`
- Package GetX (`get`), Camera (`camera`), SQLite (`sqflite`), HTTP (`http`), Cloud Firestore (`cloud_firestore`), Flutter Map (`flutter_map`): `https://pub.dev`
- OpenStreetMap & Nominatim Geocoding: `https://www.openstreetmap.org`
- Modul Praktikum Pemrograman Perangkat Bergerak (Modul 3–14)
