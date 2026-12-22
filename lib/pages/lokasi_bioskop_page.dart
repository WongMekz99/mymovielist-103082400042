// Halaman utama daftar Lokasi Bioskop / Tempat Nonton (Modul 14) menggunakan ListView dan FAB menuju OpenStreetMap.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/lokasi_controller.dart';
import '../models/lokasi_nonton.dart';
import 'pilih_lokasi_map_page.dart';

class LokasiBioskopPage extends StatelessWidget {
  const LokasiBioskopPage({super.key});

  /// Membuka halaman peta OpenStreetMap dan menerima hasil (address, latitude, longitude) dari Navigator.pop.
  Future<void> _bukaPetaPilihLokasi(LokasiController c) async {
    final hasil = await Get.to<Map<String, dynamic>>(
      () => PilihLokasiMapPage(existingLocations: c.daftarLokasi.toList()),
    );

    if (hasil == null) return;

    final lokasiBaru = LokasiNonton(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      filmId: hasil['filmId'] as String?,
      filmJudul: (hasil['filmJudul'] as String?) ?? 'Umum',
      namaTempat: (hasil['namaTempat'] as String?) ?? 'Lokasi Nonton',
      address: (hasil['address'] as String?) ?? '',
      latitude: (hasil['latitude'] as num).toDouble(),
      longitude: (hasil['longitude'] as num).toDouble(),
      createdAt: DateTime.now(),
    );

    await c.tambahLokasi(lokasiBaru);
  }

  void _konfirmasiHapus(LokasiController c, LokasiNonton lokasi) {
    Get.dialog(
      AlertDialog(
        title: const Text('Hapus Lokasi'),
        content: Text('Hapus lokasi "${lokasi.namaTempat}" dari daftar?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('BATAL')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () {
              Get.back();
              c.hapusLokasi(lokasi.id, lokasi.namaTempat);
            },
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<LokasiController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Lokasi Bioskop (Maps)',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Obx(
            () => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Chip(
                  label: Text('${c.daftarLokasi.length} lokasi'),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (c.isLoading.value && c.daftarLokasi.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (c.daftarLokasi.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer.withValues(
                        alpha: 0.45,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.map_outlined,
                      size: 54,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum Ada Lokasi Nonton',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tekan tombol Pilih di Peta untuk menandai bioskop atau lokasi menonton favoritmu via OpenStreetMap.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
          itemCount: c.daftarLokasi.length,
          itemBuilder: (context, index) {
            final lokasi = c.daftarLokasi[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.location_on_rounded,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lokasi.namaTempat,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.indigo.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Film: ${lokasi.filmJudul}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.indigo.shade700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            lokasi.address,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Lat: ${lokasi.latitude.toStringAsFixed(5)}, Lng: ${lokasi.longitude.toStringAsFixed(5)}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Hapus Lokasi',
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red.shade600,
                      ),
                      onPressed: () => _konfirmasiHapus(c, lokasi),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaPetaPilihLokasi(c),
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text('Pilih di Peta'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
    );
  }
}
