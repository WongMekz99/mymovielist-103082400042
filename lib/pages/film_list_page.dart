// Halaman Tab Daftar Film dengan search bar reaktif, chip filter genre & favorit, sort option, ListView CRUD SQLite, dan ModalBottomSheet Tambah/Edit.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../widgets/chip_filter.dart';
import '../widgets/film_form_sheet.dart';
import '../widgets/kartu_film.dart';
import 'film_detail_page.dart';
import 'film_edit_page.dart';

class FilmListPage extends StatefulWidget {
  const FilmListPage({super.key});

  @override
  State<FilmListPage> createState() => _FilmListPageState();
}

class _FilmListPageState extends State<FilmListPage> {
  final TextEditingController _searchController = TextEditingController();
  late final FilmController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<FilmController>();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Menampilkan Snackbar konfirmasi tambah film dengan action TAMBAH.
  void _tampilkanSnackbarTambah() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Mau tambah film?'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'TAMBAH',
          onPressed: () => _bukaFormSheet(),
        ),
      ),
    );
  }

  /// Membuka ModalBottomSheet formulir untuk Tambah (film == null) atau Edit (film != null).
  void _bukaFormSheet({Film? film}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FilmFormSheet(film: film),
    );
  }

  /// Menampilkan dialog konfirmasi hapus sebelum menghapus data berdasarkan ID.
  void _konfirmasiHapus(Film film) {
    Get.dialog(
      AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Hapus film ${film.judul}?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('BATAL')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () {
              Get.back();
              _controller.hapusFilm(film.id);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daftar Film',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Obx(
            () => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Chip(
                  label: Text('${_controller.filmTersaring.length} film'),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar Reaktif (Bonus X.2)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Obx(
              () => TextField(
                controller: _searchController,
                onChanged: _controller.ubahPencarian,
                decoration: InputDecoration(
                  hintText: 'Cari judul film...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _controller.searchQuery.value.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            _controller.ubahPencarian('');
                          },
                        )
                      : null,
                  isDense: true,
                ),
              ),
            ),
          ),
          // Chip Filter Genre Reaktif
          const ChipFilter(),
          // Opsi Filter Favorit & Pengurutan (Modul 3 filterFavorit + Bonus X.4)
          SizedBox(
            height: 42,
            child: Obx(() {
              final urutan = _controller.sortBy.value;
              final favoritAktif = _controller.hanyaFavorit.value;
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  FilterChip(
                    avatar: Icon(
                      favoritAktif
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 16,
                      color: favoritAktif ? Colors.amber.shade700 : null,
                    ),
                    label: const Text(
                      'Favorit (≥ 8.5)',
                      style: TextStyle(fontSize: 12),
                    ),
                    selected: favoritAktif,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => _controller.toggleFavorit(),
                  ),
                  const SizedBox(width: 8),
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Icon(Icons.sort_rounded, size: 18),
                    ),
                  ),
                  _ChipUrutan(
                    label: 'Terbaru',
                    terpilih: !favoritAktif && urutan == 'tgl_desc',
                    onTap: () {
                      _controller.hanyaFavorit.value = false;
                      _controller.gantiUrutan('tgl_desc');
                    },
                  ),
                  const SizedBox(width: 8),
                  _ChipUrutan(
                    label: 'Rating Tertinggi',
                    terpilih: !favoritAktif && urutan == 'rating_desc',
                    onTap: () {
                      _controller.hanyaFavorit.value = false;
                      _controller.gantiUrutan('rating_desc');
                    },
                  ),
                  const SizedBox(width: 8),
                  _ChipUrutan(
                    label: 'Judul A-Z',
                    terpilih: !favoritAktif && urutan == 'judul_asc',
                    onTap: () {
                      _controller.hanyaFavorit.value = false;
                      _controller.gantiUrutan('judul_asc');
                    },
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 4),
          // Daftar Film Reaktif via Obx
          Expanded(
            child: Obx(() {
              if (_controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final films = _controller.filmTersaring;
              if (films.isEmpty) {
                return _EmptyStateFilm(
                  sedangFilter:
                      _controller.filterGenre.value.isNotEmpty ||
                      _controller.searchQuery.value.isNotEmpty ||
                      _controller.hanyaFavorit.value,
                  onResetFilter: () {
                    _searchController.clear();
                    _controller.ubahPencarian('');
                    _controller.filterGenre.value = '';
                    _controller.hanyaFavorit.value = false;
                  },
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.only(top: 4, bottom: 88),
                itemCount: films.length,
                itemBuilder: (context, index) {
                  final film = films[index];
                  return KartuFilm(
                    film: film,
                    onTap: () => Get.to(() => FilmDetailPage(filmId: film.id)),
                    onLongPress: () => Get.to(() => FilmEditPage(film: film)),
                    onDoubleTap: () => _konfirmasiHapus(film),
                    onEdit: () => _bukaFormSheet(film: film),
                    onDelete: () => _konfirmasiHapus(film),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tampilkanSnackbarTambah,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
    );
  }
}

class _ChipUrutan extends StatelessWidget {
  final String label;
  final bool terpilih;
  final VoidCallback onTap;

  const _ChipUrutan({
    required this.label,
    required this.terpilih,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: terpilih,
      visualDensity: VisualDensity.compact,
      onSelected: (_) => onTap(),
    );
  }
}

/// Tampilan Empty State menarik saat daftar film atau hasil pencarian kosong (Bonus X.6).
class _EmptyStateFilm extends StatelessWidget {
  final bool sedangFilter;
  final VoidCallback onResetFilter;

  const _EmptyStateFilm({
    required this.sedangFilter,
    required this.onResetFilter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(
                  alpha: 0.45,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                sedangFilter
                    ? Icons.search_off_rounded
                    : Icons.movie_creation_outlined,
                size: 56,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              sedangFilter
                  ? 'Film Tidak Ditemukan'
                  : 'Katalog Film Masih Kosong',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              sedangFilter
                  ? 'Coba ubah kata kunci pencarian atau reset filter genre.'
                  : 'Tekan tombol Tambah di pojok kanan bawah untuk mulai mencatat film favoritmu.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (sedangFilter) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onResetFilter,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reset Filter'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
