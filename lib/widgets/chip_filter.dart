// Widget reusable ChipFilter reaktif (Obx) untuk menyaring daftar film berdasarkan genre.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../utils/statistik.dart';
import 'kartu_film.dart';

class ChipFilter extends StatelessWidget {
  const ChipFilter({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    final theme = Theme.of(context);

    return SizedBox(
      height: 46,
      child: Obx(() {
        final aktif = c.filterGenre.value;
        final opsi = ['', ...daftarGenreFilm];

        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: opsi.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final genre = opsi[index];
            final isSelected = aktif == genre;
            final label = genre.isEmpty ? 'Semua' : genre;
            final warnaAktif = genre.isEmpty
                ? theme.colorScheme.primary
                : warnaGenre(genre);

            return ChoiceChip(
              label: Text(
                label,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : theme.colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
              selected: isSelected,
              selectedColor: warnaAktif,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              checkmarkColor: Colors.white,
              onSelected: (_) {
                if (genre.isEmpty) {
                  c.filterGenre.value = '';
                } else {
                  c.gantiFilter(genre);
                }
              },
            );
          },
        );
      }),
    );
  }
}
