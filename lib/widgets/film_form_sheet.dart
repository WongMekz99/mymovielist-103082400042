// Widget ModalBottomSheet reusable untuk formulir Tambah dan Edit Film dengan tampilan identik.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../utils/statistik.dart';

class FilmFormSheet extends StatefulWidget {
  /// Jika null, form beroperasi dalam mode Tambah; jika terisi, mode Edit (pre-filled).
  final Film? film;

  const FilmFormSheet({super.key, this.film});

  @override
  State<FilmFormSheet> createState() => _FilmFormSheetState();
}

class _FilmFormSheetState extends State<FilmFormSheet> {
  late final TextEditingController _judulController;
  late final TextEditingController _catatanController;

  late final RxString _genre;
  late final RxDouble _rating;
  late final Rx<DateTime> _tglTonton;
  final RxnString _errorJudul = RxnString();

  bool get _isEditMode => widget.film != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.film;
    _judulController = TextEditingController(text: existing?.judul ?? '');
    _catatanController = TextEditingController(text: existing?.catatan ?? '');
    _genre =
        (existing != null && daftarGenreFilm.contains(existing.genre)
                ? existing.genre
                : daftarGenreFilm.first)
            .obs;
    _rating = (existing?.rating ?? 7.5).clamp(0.0, 10.0).obs;
    _tglTonton = (existing?.tglTonton ?? DateTime.now()).obs;
  }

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

  Future<void> _simpan() async {
    final c = Get.find<FilmController>();
    final judul = _judulController.text.trim();

    if (judul.length < 2) {
      _errorJudul.value = 'Judul wajib diisi minimal 2 karakter';
      c.tampilkanErrorValidasi('Judul film minimal harus 2 karakter.');
      return;
    }

    _errorJudul.value = null;

    if (_isEditMode) {
      final diperbarui = widget.film!.copyWith(
        judul: judul,
        genre: _genre.value,
        rating: _rating.value,
        tglTonton: _tglTonton.value,
        catatan: _catatanController.text.trim(),
      );
      Get.back();
      await c.updateFilm(diperbarui);
    } else {
      final filmBaru = Film(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        judul: judul,
        genre: _genre.value,
        rating: _rating.value,
        tglTonton: _tglTonton.value,
        catatan: _catatanController.text.trim(),
      );
      Get.back();
      await c.tambahFilm(filmBaru);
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
                _isEditMode ? 'Edit Film' : 'Tambah Film Baru',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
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
              const SizedBox(height: 18),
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
                      onPressed: _simpan,
                      child: Text(_isEditMode ? 'PERBARUI' : 'SIMPAN'),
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
