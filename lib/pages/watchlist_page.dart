// Halaman Watchlist Bersama (Modul 13 - Cloud Firestore) menampilkan data real-time via StreamBuilder dengan CRUD ModalBottomSheet & konfirmasi hapus.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/firestore_controller.dart';
import '../models/watchlist_item.dart';
import '../utils/statistik.dart';
import '../widgets/kartu_film.dart';

class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  Color _warnaPrioritas(String prioritas) {
    switch (prioritas) {
      case 'Tinggi':
        return Colors.red.shade700;
      case 'Rendah':
        return Colors.green.shade700;
      case 'Sedang':
      default:
        return Colors.amber.shade800;
    }
  }

  void _bukaFormWatchlist(BuildContext context, {WatchlistItem? item}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _FormWatchlistSheet(item: item),
    );
  }

  void _konfirmasiHapus(FirestoreController c, WatchlistItem item) {
    Get.dialog(
      AlertDialog(
        title: const Text('Hapus dari Watchlist'),
        content: Text('Hapus "${item.judulFilm}" dari Watchlist Bersama?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('BATAL')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () {
              Get.back();
              c.deleteWatchlist(item.id, item.judulFilm);
            },
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FirestoreController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Watchlist Bersama',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Chip(
                avatar: Icon(Icons.bolt_rounded, size: 16),
                label: Text('Real-time'),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<WatchlistItem>>(
        stream: c.streamWatchlist(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Menghubungkan ke Cloud Firestore...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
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
                      'Tidak Dapat Memuat Watchlist',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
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

          final items = snapshot.data ?? [];
          if (items.isEmpty) {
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
                        Icons.playlist_add_rounded,
                        size: 52,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Watchlist Bersama Masih Kosong',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Usulkan film untuk ditonton bersama. Data tersinkron otomatis lewat Cloud Firestore.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => _bukaFormWatchlist(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Usulkan Film'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final genreColor = warnaGenre(item.genre);
              final prioritasColor = _warnaPrioritas(item.prioritas);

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
                          Icons.playlist_play_rounded,
                          color: genreColor,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.judulFilm,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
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
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: prioritasColor.withValues(
                                      alpha: 0.14,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Prioritas: ${item.prioritas}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: prioritasColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  size: 14,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Diusulkan oleh ${item.diusulkanOleh.isEmpty ? "Anonim" : item.diusulkanOleh}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (item.catatan.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                item.catatan,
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
                            tooltip: 'Edit Watchlist',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.edit_outlined,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                            onPressed: () =>
                                _bukaFormWatchlist(context, item: item),
                          ),
                          IconButton(
                            tooltip: 'Hapus Watchlist',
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
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaFormWatchlist(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Watchlist'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
    );
  }
}

class _FormWatchlistSheet extends StatefulWidget {
  final WatchlistItem? item;

  const _FormWatchlistSheet({this.item});

  @override
  State<_FormWatchlistSheet> createState() => _FormWatchlistSheetState();
}

class _FormWatchlistSheetState extends State<_FormWatchlistSheet> {
  late final TextEditingController _judulController;
  late final TextEditingController _pengusulController;
  late final TextEditingController _catatanController;

  late final RxString _genre;
  late final RxString _prioritas;
  final RxnString _errorJudul = RxnString();

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.item;
    _judulController = TextEditingController(text: existing?.judulFilm ?? '');
    _pengusulController = TextEditingController(
      text: existing?.diusulkanOleh.isNotEmpty == true
          ? existing!.diusulkanOleh
          : 'Veryandra',
    );
    _catatanController = TextEditingController(text: existing?.catatan ?? '');
    _genre =
        (existing != null && daftarGenreFilm.contains(existing.genre)
                ? existing.genre
                : daftarGenreFilm.first)
            .obs;
    _prioritas =
        (existing != null &&
                    daftarPrioritasWatchlist.contains(existing.prioritas)
                ? existing.prioritas
                : 'Sedang')
            .obs;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _pengusulController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final judul = _judulController.text.trim();
    if (judul.length < 2) {
      _errorJudul.value = 'Judul film minimal 2 karakter';
      return;
    }

    _errorJudul.value = null;
    final c = Get.find<FirestoreController>();
    final data = WatchlistItem(
      id: widget.item?.id ?? '',
      judulFilm: judul,
      genre: _genre.value,
      diusulkanOleh: _pengusulController.text.trim(),
      prioritas: _prioritas.value,
      catatan: _catatanController.text.trim(),
      updatedAt: DateTime.now(),
    );

    Get.back();
    if (_isEdit) {
      await c.updateWatchlist(data);
    } else {
      await c.addWatchlist(data);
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
                _isEdit ? 'Edit Watchlist Bersama' : 'Tambah Watchlist Bersama',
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
                    child: Obx(
                      () => DropdownButtonFormField<String>(
                        initialValue: _prioritas.value,
                        decoration: const InputDecoration(
                          labelText: 'Prioritas',
                          prefixIcon: Icon(Icons.flag_outlined),
                        ),
                        items: daftarPrioritasWatchlist
                            .map(
                              (p) => DropdownMenuItem<String>(
                                value: p,
                                child: Text(p),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) _prioritas.value = val;
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pengusulController,
                decoration: const InputDecoration(
                  labelText: 'Diusulkan Oleh',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _catatanController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan / Alasan Menonton',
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
