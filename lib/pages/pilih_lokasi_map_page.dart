// Halaman kedua OpenStreetMap (Modul 14) menampilkan seluruh marker tersimpan, memilih titik, mengambil address/lat/lng, dan mengembalikan via Navigator.pop.

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/film_controller.dart';
import '../models/lokasi_nonton.dart';
import '../utils/geocoding_helper.dart';

class PilihLokasiMapPage extends StatefulWidget {
  final List<LokasiNonton> existingLocations;

  const PilihLokasiMapPage({super.key, required this.existingLocations});

  @override
  State<PilihLokasiMapPage> createState() => _PilihLokasiMapPageState();
}

class _PilihLokasiMapPageState extends State<PilihLokasiMapPage> {
  static const LatLng _defaultCenter = LatLng(-6.973007, 107.630421);

  final TextEditingController _namaTempatController = TextEditingController();
  LatLng? _selectedPoint;
  String _selectedAddress = '';
  bool _sedangAmbilAlamat = false;

  String? _selectedFilmId;
  String _selectedFilmJudul = 'Umum';

  @override
  void initState() {
    super.initState();
    final filmController = Get.find<FilmController>();
    if (filmController.daftarFilm.isNotEmpty) {
      _selectedFilmId = filmController.daftarFilm.first.id;
      _selectedFilmJudul = filmController.daftarFilm.first.judul;
    }
  }

  @override
  void dispose() {
    _namaTempatController.dispose();
    super.dispose();
  }

  /// Menangani tap pada peta OpenStreetMap dan mengambil alamat via Nominatim reverse geocoding.
  Future<void> _onTapMap(TapPosition tapPosition, LatLng point) async {
    setState(() {
      _selectedPoint = point;
      _sedangAmbilAlamat = true;
      _selectedAddress = 'Mengambil alamat...';
    });

    final alamat = await GeocodingHelper.getAddressFromLatLng(
      point.latitude,
      point.longitude,
    );

    if (!mounted) return;
    setState(() {
      _selectedAddress = alamat;
      _sedangAmbilAlamat = false;
    });
  }

  /// Mengembalikan data address, latitude, longitude, dan relasi film ke halaman utama melalui Navigator.pop.
  void _konfirmasiLokasi() {
    final point = _selectedPoint;
    if (point == null) return;

    final namaTempat = _namaTempatController.text.trim().isEmpty
        ? 'Bioskop / Lokasi Nonton'
        : _namaTempatController.text.trim();

    Navigator.pop(context, <String, dynamic>{
      'namaTempat': namaTempat,
      'address': _selectedAddress,
      'latitude': point.latitude,
      'longitude': point.longitude,
      'filmId': _selectedFilmId,
      'filmJudul': _selectedFilmJudul,
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filmController = Get.find<FilmController>();
    final initialCenter = widget.existingLocations.isNotEmpty
        ? LatLng(
            widget.existingLocations.first.latitude,
            widget.existingLocations.first.longitude,
          )
        : _defaultCenter;

    final markers = <Marker>[
      // Seluruh marker untuk lokasi yang telah ditambahkan sebelumnya
      ...widget.existingLocations.map(
        (loc) => Marker(
          point: LatLng(loc.latitude, loc.longitude),
          width: 40,
          height: 40,
          child: Tooltip(
            message: '${loc.namaTempat} (${loc.filmJudul})',
            child: const Icon(
              Icons.location_pin,
              color: Colors.redAccent,
              size: 38,
            ),
          ),
        ),
      ),
      // Marker untuk titik baru yang sedang dipilih pengguna
      if (_selectedPoint != null)
        Marker(
          point: _selectedPoint!,
          width: 44,
          height: 44,
          child: const Icon(
            Icons.add_location_alt_rounded,
            color: Colors.green,
            size: 42,
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Lokasi (OpenStreetMap)')),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: initialCenter,
                    initialZoom: 13.5,
                    onTap: _onTapMap,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                          'com.veryandra.mymovielist.mymovielist',
                    ),
                    MarkerLayer(markers: markers),
                  ],
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.touch_app_rounded,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Ketuk satu titik di peta untuk mengambil alamat & koordinat.',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Panel detail titik terpilih & tombol konfirmasi Navigator.pop
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: _selectedPoint == null
                  ? const Text(
                      'Belum ada titik dipilih. Ketuk lokasi bioskop atau tempat menonton pada peta di atas.',
                      textAlign: TextAlign.center,
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _namaTempatController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Bioskop / Tempat',
                            hintText: 'Contoh: CGV PVJ / XXI TSM',
                            prefixIcon: Icon(Icons.theaters_outlined),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (filmController.daftarFilm.isNotEmpty)
                          DropdownButtonFormField<String>(
                            initialValue: _selectedFilmId,
                            decoration: const InputDecoration(
                              labelText: 'Hubungkan ke Film',
                              prefixIcon: Icon(Icons.movie_outlined),
                              isDense: true,
                            ),
                            items: filmController.daftarFilm
                                .map(
                                  (f) => DropdownMenuItem<String>(
                                    value: f.id,
                                    child: Text(
                                      f.judul,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val == null) return;
                              final film = filmController.cariFilmById(val);
                              setState(() {
                                _selectedFilmId = val;
                                _selectedFilmJudul = film?.judul ?? 'Umum';
                              });
                            },
                          ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.place_outlined, size: 18),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _selectedAddress,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Lat: ${_selectedPoint!.latitude.toStringAsFixed(6)}, Lng: ${_selectedPoint!.longitude.toStringAsFixed(6)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: _sedangAmbilAlamat
                              ? null
                              : _konfirmasiLokasi,
                          icon: _sedangAmbilAlamat
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.check_rounded),
                          label: Text(
                            _sedangAmbilAlamat
                                ? 'Mengambil Alamat...'
                                : 'Gunakan Lokasi Ini',
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
