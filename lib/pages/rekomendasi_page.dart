// Halaman Rekomendasi Film (Modul 12 - HTTP REST API mockapi.io) dengan kondisi loading, error, data kosong, dan CRUD.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/http_controller.dart';
import '../models/rekomendasi_film.dart';
import '../utils/statistik.dart';
import '../widgets/kartu_film.dart';

class RekomendasiPage extends StatelessWidget {
  const RekomendasiPage({super.key});

  void _bukaFormRekomendasi(BuildContext context, {RekomendasiFilm? item}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _FormRekomendasiSheet(item: item),
    );
  }

  void _konfirmasiHapus(HttpController c, RekomendasiFilm item) {
    Get.dialog(
      AlertDialog(
        title: const Text('Hapus Rekomendasi'),
        content: Text('Hapus rekomendasi film "${item.judul}" dari server?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('BATAL')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () {
              Get.back();
              c.deleteRekomendasi(item.id);
            },
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<HttpController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rekomendasi (API)',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang dari Server',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: c.fetchAll,
          ),
        ],
      ),
      body: Obx(() {
        // 1. Kondisi Memuat (Loading)
        if (c.isLoading.value && c.daftarRekomendasi.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Memuat rekomendasi film dari server...'),
              ],
            ),
          );
        }

        // 2. Kondisi Galat (Error)
        if (c.errorMessage.value.isNotEmpty && c.daftarRekomendasi.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 56,
                    color: Colors.red.shade600,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Gagal Memuat Data',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    c.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: c.fetchAll,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        // 3. Kondisi Data Kosong
        if (c.daftarRekomendasi.isEmpty) {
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
                      Icons.public_rounded,
                      size: 52,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum Ada Rekomendasi Film',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tambahkan rekomendasi film pertamamu ke REST API mockapi.io.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _bukaFormRekomendasi(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Tambah Rekomendasi'),
                  ),
                ],
              ),
            ),
          );
        }

        // 4. Daftar Data dari API
        return RefreshIndicator(
          onRefresh: c.fetchAll,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: c.daftarRekomendasi.length,
            itemBuilder: (context, index) {
              final item = c.daftarRekomendasi[index];
              final genreColor = warnaGenre(item.genre);

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: genreColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.local_movies_rounded,
                          color: genreColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.judul,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: genreColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    item.genre,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: genreColor,
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 15,
                                      color: Colors.amber,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      item.rating.toStringAsFixed(1),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                                if (item.tahun.trim().isNotEmpty)
                                  Text(
                                    '(${item.tahun})',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                            if (item.sinopsis.trim().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                item.sinopsis,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit Rekomendasi',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.edit_outlined,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                            onPressed: () =>
                                _bukaFormRekomendasi(context, item: item),
                          ),
                          IconButton(
                            tooltip: 'Hapus Rekomendasi',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: Colors.red.shade600,
                            ),
                            onPressed: () => _konfirmasiHapus(c, item),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaFormRekomendasi(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Rekomendasi'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
    );
  }
}

class _FormRekomendasiSheet extends StatefulWidget {
  final RekomendasiFilm? item;

  const _FormRekomendasiSheet({this.item});

  @override
  State<_FormRekomendasiSheet> createState() => _FormRekomendasiSheetState();
}

class _FormRekomendasiSheetState extends State<_FormRekomendasiSheet> {
  late final TextEditingController _judulController;
  late final TextEditingController _tahunController;
  late final TextEditingController _sinopsisController;
  late final RxString _genre;
  late final RxDouble _rating;
  final RxnString _errorJudul = RxnString();

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.item;
    _judulController = TextEditingController(text: existing?.judul ?? '');
    _tahunController = TextEditingController(
      text: existing?.tahun.isNotEmpty == true ? existing!.tahun : '2026',
    );
    _sinopsisController = TextEditingController(text: existing?.sinopsis ?? '');
    _genre =
        (existing != null && daftarGenreFilm.contains(existing.genre)
                ? existing.genre
                : daftarGenreFilm.first)
            .obs;
    _rating = (existing?.rating ?? 8.0).clamp(0.0, 10.0).obs;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _tahunController.dispose();
    _sinopsisController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final judul = _judulController.text.trim();
    if (judul.length < 2) {
      _errorJudul.value = 'Judul minimal 2 karakter';
      return;
    }

    _errorJudul.value = null;
    final c = Get.find<HttpController>();
    final data = RekomendasiFilm(
      id: widget.item?.id ?? '',
      judul: judul,
      genre: _genre.value,
      rating: _rating.value,
      tahun: _tahunController.text.trim(),
      sinopsis: _sinopsisController.text.trim(),
    );

    Get.back();
    if (_isEdit) {
      await c.updateRekomendasi(data);
    } else {
      await c.addRekomendasi(data);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                _isEdit ? 'Edit Rekomendasi Film' : 'Tambah Rekomendasi Film',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Obx(
                () => TextField(
                  controller: _judulController,
                  onChanged: (val) {
                    if (val.trim().length >= 2 && _errorJudul.value != null) {
                      _errorJudul.value = null;
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Judul Film *',
                    prefixIcon: const Icon(Icons.movie_outlined),
                    errorText: _errorJudul.value,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Obx(
                      () => DropdownButtonFormField<String>(
                        initialValue: _genre.value,
                        decoration: const InputDecoration(
                          labelText: 'Genre',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: daftarGenreFilm
                            .map(
                              (g) => DropdownMenuItem<String>(
                                value: g,
                                child: Text(g),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) _genre.value = val;
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _tahunController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Tahun',
                        hintText: '2026',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Rating',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${_rating.value.toStringAsFixed(1)} / 10.0',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Slider(
                      value: _rating.value,
                      min: 0.0,
                      max: 10.0,
                      divisions: 20,
                      label: _rating.value.toStringAsFixed(1),
                      onChanged: (val) => _rating.value = val,
                    ),
                  ],
                ),
              ),
              TextField(
                controller: _sinopsisController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Sinopsis Singkat',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      child: const Text('BATAL'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _submit,
                      child: Text(_isEdit ? 'PERBARUI' : 'SIMPAN'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
