// Halaman Detail Film dengan Hero poster, judul besar, chip genre berwarna, rating bintang, tanggal, catatan, dan FAB kamera.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../utils/statistik.dart';
import '../widgets/kartu_film.dart';
import 'film_edit_page.dart';
import 'kamera_page.dart';

class FilmDetailPage extends StatelessWidget {
  final String filmId;

  const FilmDetailPage({super.key, required this.filmId});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    final theme = Theme.of(context);

    return Obx(() {
      final film = c.cariFilmById(filmId);
      if (film == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Detail Film')),
          body: const Center(child: Text('Film tidak ditemukan.')),
        );
      }

      final genreColor = warnaGenre(film.genre);
      final jumlahBintangPenuh = (film.rating / 2).floor();
      final adaSetengahBintang = (film.rating / 2) - jumlahBintangPenuh >= 0.5;

      return Scaffold(
        appBar: AppBar(
          title: const Text('Detail Film'),
          actions: [
            IconButton(
              tooltip: 'Edit Film',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Get.to(() => FilmEditPage(film: film)),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Poster / Placeholder dengan Hero Animation (Bonus X.1)
              Center(
                child: Hero(
                  tag: 'poster-${film.id}',
                  child: PosterFilmWidget(
                    film: film,
                    width: double.infinity,
                    height: 260,
                    borderRadius: 18,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              // Judul Besar
              Text(
                film.judul,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              // Chip Genre Berwarna & Tanggal Tonton
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    avatar: const Icon(
                      Icons.local_movies_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: Text(
                      film.genre,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: genreColor,
                    side: BorderSide.none,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        formatTanggal(film.tglTonton),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Rating Bintang (skala 5 bintang dari nilai 0-10)
              Row(
                children: [
                  ...List.generate(5, (index) {
                    if (index < jumlahBintangPenuh) {
                      return const Icon(
                        Icons.star_rounded,
                        color: Colors.amber,
                        size: 26,
                      );
                    } else if (index == jumlahBintangPenuh &&
                        adaSetengahBintang) {
                      return const Icon(
                        Icons.star_half_rounded,
                        color: Colors.amber,
                        size: 26,
                      );
                    } else {
                      return const Icon(
                        Icons.star_outline_rounded,
                        color: Colors.amber,
                        size: 26,
                      );
                    }
                  }),
                  const SizedBox(width: 8),
                  Text(
                    '${film.rating.toStringAsFixed(1)} / 10.0',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // Catatan di dalam Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.notes_rounded,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Catatan Tontonan',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        film.catatan.trim().isEmpty
                            ? 'Belum ada catatan untuk film ini.'
                            : film.catatan,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Get.to(() => KameraFilmPage(filmId: film.id)),
          icon: const Icon(Icons.camera_alt_rounded),
          label: const Text('Foto Poster'),
        ),
      );
    });
  }
}
