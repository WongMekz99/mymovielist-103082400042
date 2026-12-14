// Halaman KameraFilmPage untuk mengambil foto poster film dengan preview, switch kamera, thumbnail 60x60, dan ModalBottomSheet.

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../widgets/kartu_film.dart';

class KameraFilmPage extends StatefulWidget {
  final String filmId;

  const KameraFilmPage({super.key, required this.filmId});

  @override
  State<KameraFilmPage> createState() => _KameraFilmPageState();
}

class _KameraFilmPageState extends State<KameraFilmPage> {
  List<CameraDescription> _daftarKamera = [];
  CameraController? _cameraController;
  int _indeksKameraAktif = 0;

  bool _sedangInisialisasi = true;
  bool _sedangMemotret = false;
  String? _pesanError;
  String? _pathFotoTerakhir;

  @override
  void initState() {
    super.initState();
    _inisialisasiDaftarKamera();
  }

  /// Mendeteksi seluruh kamera yang tersedia dan memilih kamera belakang sebagai default.
  Future<void> _inisialisasiDaftarKamera() async {
    try {
      final cameras = await availableCameras();
      if (!mounted) return;

      if (cameras.isEmpty) {
        setState(() {
          _sedangInisialisasi = false;
          _pesanError = 'Tidak ada kamera yang terdeteksi pada perangkat ini.';
        });
        return;
      }

      _daftarKamera = cameras;
      final indexBelakang = cameras.indexWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
      );
      _indeksKameraAktif = indexBelakang != -1 ? indexBelakang : 0;

      await _aktifkanKamera(_daftarKamera[_indeksKameraAktif]);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sedangInisialisasi = false;
        _pesanError = 'Gagal mengakses kamera: $e';
      });
    }
  }

  /// Menginisialisasi CameraController untuk kamera tertentu setelah men-dispose controller lama.
  Future<void> _aktifkanKamera(CameraDescription kamera) async {
    setState(() {
      _sedangInisialisasi = true;
      _pesanError = null;
    });

    final controllerLama = _cameraController;
    _cameraController = null;
    await controllerLama?.dispose();

    final controllerBaru = CameraController(
      kamera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await controllerBaru.initialize();
      if (!mounted) {
        await controllerBaru.dispose();
        return;
      }
      setState(() {
        _cameraController = controllerBaru;
        _sedangInisialisasi = false;
      });
    } catch (e) {
      await controllerBaru.dispose();
      if (!mounted) return;
      setState(() {
        _sedangInisialisasi = false;
        _pesanError = 'Gagal memulai preview kamera: $e';
      });
    }
  }

  /// Bergantian antara kamera belakang dan kamera depan tanpa restart aplikasi.
  Future<void> _switchKamera() async {
    if (_daftarKamera.length < 2 || _sedangInisialisasi) return;
    _indeksKameraAktif = (_indeksKameraAktif + 1) % _daftarKamera.length;
    await _aktifkanKamera(_daftarKamera[_indeksKameraAktif]);
  }

  /// Mengambil foto poster dan menampilkan thumbnail 60x60 di pojok kanan atas.
  Future<void> _ambilFoto() async {
    final controller = _cameraController;
    if (controller == null ||
        !controller.value.isInitialized ||
        _sedangMemotret) {
      return;
    }

    setState(() => _sedangMemotret = true);
    try {
      final XFile hasil = await controller.takePicture();
      if (!mounted) return;
      setState(() {
        _pathFotoTerakhir = hasil.path;
        _sedangMemotret = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangMemotret = false);
      Get.find<FilmController>().tampilkanErrorValidasi(
        'Gagal mengambil foto: $e',
      );
    }
  }

  /// Membuka ModalBottomSheet berisi pratinjau foto full-size, tombol Close, dan Gunakan Foto Ini.
  void _bukaPreviewBottomSheet() {
    final path = _pathFotoTerakhir;
    if (path == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Text(
                  'Pratinjau Poster Film',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(sheetContext).size.height * 0.55,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: buildGambarDariPath(path, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.close_rounded),
                        label: const Text('Close'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          final c = Get.find<FilmController>();
                          c.setPosterPath(widget.filmId, path);
                          Get.back(); // Tutup ModalBottomSheet
                          Get.back(); // Kembali ke halaman Detail Film
                        },
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Gunakan Foto Ini'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _cameraController;
    final siapPreview = controller != null && controller.value.isInitialized;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Preview Kamera / Loading / Error
            if (_sedangInisialisasi)
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 12),
                    Text(
                      'Menyiapkan kamera...',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              )
            else if (_pesanError != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.videocam_off_rounded,
                        color: Colors.white70,
                        size: 56,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _pesanError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => Get.back(),
                        child: const Text('Kembali'),
                      ),
                    ],
                  ),
                ),
              )
            else if (siapPreview)
              Center(child: CameraPreview(controller)),

            // Tombol Kembali di pojok kiri atas
            Positioned(
              top: 16,
              left: 16,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  tooltip: 'Kembali',
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Get.back(),
                ),
              ),
            ),

            // Thumbnail hasil foto 60x60 di pojok kanan atas
            if (_pathFotoTerakhir != null)
              Positioned(
                top: 16,
                right: 16,
                child: GestureDetector(
                  onTap: _bukaPreviewBottomSheet,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [
                        BoxShadow(color: Colors.black45, blurRadius: 6),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: buildGambarDariPath(
                        _pathFotoTerakhir!,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),

            // Kontrol Capture & Switch Camera di bagian bawah
            Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const SizedBox(width: 52),
                  // Tombol Capture
                  GestureDetector(
                    onTap: siapPreview && !_sedangMemotret ? _ambilFoto : null,
                    child: Container(
                      width: 74,
                      height: 74,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _sedangMemotret
                              ? Colors.grey.shade400
                              : Colors.white,
                        ),
                      ),
                    ),
                  ),
                  // Tombol Switch Camera
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.black54,
                    child: IconButton(
                      tooltip: 'Ganti Kamera',
                      icon: const Icon(
                        Icons.cameraswitch_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                      onPressed:
                          _daftarKamera.length >= 2 && !_sedangInisialisasi
                          ? _switchKamera
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
