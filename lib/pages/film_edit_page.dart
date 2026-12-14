// Halaman Edit Film dengan form pre-filled dari data film yang dipilih serta tombol BATAL dan PERBARUI.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../utils/statistik.dart';

class FilmEditPage extends StatefulWidget {
  final Film film;

  const FilmEditPage({super.key, required this.film});

  @override
  State<FilmEditPage> createState() => _FilmEditPageState();
}

class _FilmEditPageState extends State<FilmEditPage> {
  late final TextEditingController _judulController;
  late final TextEditingController _catatanController;

  late final RxString _genre;
  late final RxDouble _rating;
  late final Rx<DateTime> _tglTonton;
  final RxnString _errorJudul = RxnString();

  @override
  void initState() {
    super.initState();
    _judulController = TextEditingController(text: widget.film.judul);
    _catatanController = TextEditingController(text: widget.film.catatan);
    _genre =
        (daftarGenreFilm.contains(widget.film.genre)
                ? widget.film.genre
                : daftarGenreFilm.first)
            .obs;
    _rating = widget.film.rating.clamp(0.0, 10.0).obs;
    _tglTonton = widget.film.tglTonton.obs;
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

  void _perbaruiFilm() {
    final c = Get.find<FilmController>();
    final judul = _judulController.text.trim();

    if (judul.length < 2) {
      _errorJudul.value = 'Judul wajib diisi minimal 2 karakter';
      c.tampilkanErrorValidasi('Judul film minimal harus 2 karakter.');
      return;
    }

    _errorJudul.value = null;
    final filmTerbaru = widget.film.copyWith(
      judul: judul,
      genre: _genre.value,
      rating: _rating.value,
      tglTonton: _tglTonton.value,
      catatan: _catatanController.text.trim(),
    );

    c.updateFilm(filmTerbaru);
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Film')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  prefixIcon: const Icon(Icons.movie_outlined),
                  errorText: _errorJudul.value,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: _genre.value,
                decoration: const InputDecoration(
                  labelText: 'Genre',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: daftarGenreFilm
                    .map(
                      (g) => DropdownMenuItem<String>(value: g, child: Text(g)),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) _genre.value = val;
                },
              ),
            ),
            const SizedBox(height: 14),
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
            const SizedBox(height: 8),
            Obx(
              () => OutlinedButton.icon(
                onPressed: _pilihTanggal,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(
                  'Tanggal Tonton: ${formatTanggal(_tglTonton.value)}',
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _catatanController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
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
                    onPressed: _perbaruiFilm,
                    child: const Text('PERBARUI'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
