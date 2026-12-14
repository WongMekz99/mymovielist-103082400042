// Halaman Tab Daftar Film dengan search bar reaktif, chip filter genre, sort option, ListView CRUD, dan FAB dialog tambah film.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../utils/statistik.dart';
import '../widgets/chip_filter.dart';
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
          onPressed: _bukaDialogTambahFilm,
        ),
      ),
    );
  }

  /// Membuka Dialog Form untuk menambahkan film baru.
  void _bukaDialogTambahFilm() {
    Get.dialog(const _DialogTambahFilm(), barrierDismissible: false);
  }

  /// Menampilkan dialog konfirmasi hapus saat item film di-double tap.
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

/// Dialog Form tambah film baru dengan validasi judul, dropdown genre, slider rating, dan date picker.
class _DialogTambahFilm extends StatefulWidget {
  const _DialogTambahFilm();

  @override
  State<_DialogTambahFilm> createState() => _DialogTambahFilmState();
}

class _DialogTambahFilmState extends State<_DialogTambahFilm> {
  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();

  final RxString _genre = daftarGenreFilm.first.obs;
  final RxDouble _rating = 7.5.obs;
  final Rx<DateTime> _tglTonton = DateTime.now().obs;
  final RxnString _errorJudul = RxnString();

  @override
  void dispose() {
    _judulController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final terpilih = await showDatePicker(
      context: context,
      initialDate: _tglTonton.value,
      firstDate: DateTime(1990),
      lastDate: DateTime(2100),
    );
    if (terpilih != null) {
      _tglTonton.value = terpilih;
    }
  }

  void _simpanFilm() {
    final c = Get.find<FilmController>();
    final judul = _judulController.text.trim();

    if (judul.length < 2) {
      _errorJudul.value = 'Judul wajib diisi minimal 2 karakter';
      c.tampilkanErrorValidasi('Judul film minimal harus 2 karakter.');
      return;
    }

    _errorJudul.value = null;
    final filmBaru = Film(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      judul: judul,
      genre: _genre.value,
      rating: _rating.value,
      tglTonton: _tglTonton.value,
      catatan: _catatanController.text.trim(),
    );

    Get.back();
    c.tambahFilm(filmBaru);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Tambah Film Baru',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(
                () => TextField(
                  controller: _judulController,
                  onChanged: (value) {
                    if (value.trim().length >= 2 && _errorJudul.value != null) {
                      _errorJudul.value = null;
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Judul Film *',
                    hintText: 'Contoh: Oppenheimer',
                    prefixIcon: const Icon(Icons.movie_outlined),
                    errorText: _errorJudul.value,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => DropdownButtonFormField<String>(
                  initialValue: _genre.value,
                  decoration: const InputDecoration(
                    labelText: 'Genre',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: daftarGenreFilm
                      .map(
                        (g) =>
                            DropdownMenuItem<String>(value: g, child: Text(g)),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) _genre.value = val;
                  },
                ),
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
              const SizedBox(height: 4),
              Obx(
                () => OutlinedButton.icon(
                  onPressed: _pilihTanggal,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(
                    'Tanggal Tonton: ${formatTanggal(_tglTonton.value)}',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _catatanController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan',
                  hintText: 'Tulis kesan atau ulasan singkat...',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('BATAL')),
        FilledButton(onPressed: _simpanFilm, child: const Text('SIMPAN')),
      ],
    );
  }
}
