# MyMovieList — Katalog Film Pribadi (UTS PPB)

Aplikasi mobile berbasis Flutter untuk mencatat, mengelola, menyaring, dan memotret poster film yang sudah atau ingin ditonton, dibangun menggunakan arsitektur multi-file dengan **GetX** dan **Camera**.

## Identitas Mahasiswa

| Item | Keterangan |
| :--- | :--- |
| **Nama Lengkap** | Veryandra Putra Peztaria |
| **NIM** | 103082400042 |
| **Kelas** | SE-07-02 |
| **Mata Kuliah** | Pemrograman Perangkat Bergerak (PPB) — UTS |
| **Repository** | `mymovielist-103082400042` |

## Fitur Utama

1. **Beranda (Stack Layout & Statistik Reaktif)**
   - Header gradient dengan kartu statistik tumpang tindih (**Total Film**, **Rata Rating**, **Genre Top**) yang diperbarui otomatis menggunakan `Obx`.
   - Daftar horizontal maksimal 3 film terbaru berdasarkan tanggal tonton.
2. **Daftar Film (CRUD, Filter, Pencarian & Pengurutan)**
   - **Tambah Film**: FAB menampilkan Snackbar `"Mau tambah film?"` dengan action `"TAMBAH"` menuju Dialog Form (Judul dengan validasi min. 2 karakter, Dropdown 5 genre, Slider rating `0.0–10.0` step `0.5`, DatePicker tanggal tonton, Catatan).
   - **Interaksi Gesture**: `onTap` (Detail Film), `onLongPress` (Edit Film pre-filled), `onDoubleTap` (Dialog konfirmasi Hapus).
   - **Filter & Bonus**: Chip filter genre reaktif, chip **Favorit (≥ 8.5)** berbasis `filterFavorit`, Search bar pencarian judul reaktif, opsi pengurutan (Terbaru, Rating Tertinggi, Judul A-Z), Empty State ilustratif, dan Hero Animation.
3. **Detail Film & Integrasi Kamera**
   - Menampilkan poster (atau placeholder), judul besar, chip genre berwarna, rating bintang, tanggal tonton, dan catatan di dalam `Card`.
   - **KameraFilmPage**: Preview kamera belakang (default), tombol Switch Camera (depan/belakang tanpa restart), tombol Capture dengan thumbnail `60x60` di pojok kanan atas, serta `ModalBottomSheet` pratinjau full-size dengan tombol `Close` dan `Gunakan Foto Ini`.
4. **Profil & Tema**
   - Form biodata (Nama Lengkap, NIM, Kelas, Email) dengan icon prefix dan tombol Simpan.
   - Toggle **Dark Mode** reaktif menggunakan GetX (`Get.changeThemeMode`).
5. **Unit Testing & CI/CD**
   - Unit test fungsi statistik (`hitungRataRating`, `genreTerbanyak`, `filterFavorit`) pada `test/statistik_test.dart`.
   - GitHub Actions workflow (`.github/workflows/flutter_ci.yml`) untuk `dart format`, `flutter analyze`, dan `flutter test`.

## Struktur Folder

```text
lib/
├── main.dart
├── models/
│   └── film.dart
├── controllers/
│   └── film_controller.dart
├── pages/
│   ├── home_page.dart
│   ├── beranda_page.dart
│   ├── film_list_page.dart
│   ├── profil_page.dart
│   ├── film_detail_page.dart
│   ├── film_edit_page.dart
│   └── kamera_page.dart
├── utils/
│   └── statistik.dart
└── widgets/
    ├── kartu_film.dart
    └── chip_filter.dart
test/
└── statistik_test.dart
```

## Tech Stack

- **Flutter** (Material 3) & **Dart**
- **GetX** (`get`) — Reactive state management (`Obx`), dependency injection (`Get.put` / `Get.find`), routing (`Get.to` / `Get.back`), snackbar, dan theme switching
- **Camera** (`camera`) — Preview kamera, switch kamera depan/belakang, dan pengambilan foto poster
- **Flutter Test** (`flutter_test`) — Unit testing fungsi statistik
- **GitHub Actions** — Automated CI (`flutter analyze` & `flutter test`)

## Screenshot Aplikasi

| Beranda | Daftar Film & Filter Favorit | Dialog Tambah Film |
| :---: | :---: | :---: |
| ![Beranda](docs/screenshots/01_beranda.png) | ![Daftar Film](docs/screenshots/02_daftar_film.png) | ![Tambah Film](docs/screenshots/03_tambah_film.png) |

| Detail Film | Edit Film | Kamera Poster | Pratinjau Foto | Profil (Light) | Profil (Dark) |
| :---: | :---: | :---: | :---: | :---: | :---: |
| ![Detail Film](docs/screenshots/04_detail_film.png) | ![Edit Film](docs/screenshots/05_edit_film.png) | ![Kamera Poster](docs/screenshots/08_kamera.png) | ![Pratinjau Foto](docs/screenshots/09_kamera_preview.png) | ![Profil Light](docs/screenshots/06_profil.png) | ![Profil Dark](docs/screenshots/07_profil_dark.png) |

## Cara Menjalankan Aplikasi

1. Pastikan Flutter SDK telah terpasang (`flutter doctor`).
2. Clone repository ini:
   ```bash
   git clone https://github.com/WongMekz99/mymovielist-103082400042.git
   cd mymovielist-103082400042
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Jalankan unit test dan analisis kode:
   ```bash
   flutter analyze
   flutter test
   ```
5. Jalankan aplikasi di emulator/perangkat Android:
   ```bash
   flutter run
   ```

## Referensi & Credit

- Dokumentasi Resmi Flutter: [https://docs.flutter.dev](https://docs.flutter.dev)
- Dokumentasi Package GetX: [https://pub.dev/packages/get](https://pub.dev/packages/get)
- Dokumentasi Package Camera: [https://pub.dev/packages/camera](https://pub.dev/packages/camera)
- Modul Praktikum Pemrograman Perangkat Bergerak (Modul 3 – 10)
