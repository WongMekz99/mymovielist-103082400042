// Widget reusable KartuFilm dan helper warna genre serta tampilan poster untuk daftar & detail film.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/film.dart';
import '../utils/statistik.dart';

/// Mengembalikan warna aksen konsisten berdasarkan genre film.
Color warnaGenre(String genre) {
  switch (genre) {
    case 'Action':
      return Colors.red.shade600;
    case 'Drama':
      return Colors.indigo.shade600;
    case 'Comedy':
      return Colors.amber.shade800;
    case 'Horror':
      return Colors.deepPurple.shade700;
    case 'Sci-Fi':
      return Colors.teal.shade700;
    default:
      return Colors.blueGrey.shade600;
  }
}

/// Menampilkan gambar dari path lokal (Android/iOS) atau blob URL (Web).
Widget buildGambarDariPath(
  String path, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
}) {
  if (kIsWeb) {
    return Image.network(path, width: width, height: height, fit: fit);
  }
  return Image.file(File(path), width: width, height: height, fit: fit);
}

/// Widget reusable untuk menampilkan poster film dari path lokal atau placeholder ikon.
class PosterFilmWidget extends StatelessWidget {
  final Film film;
  final double width;
  final double height;
  final double borderRadius;

  const PosterFilmWidget({
    super.key,
    required this.film,
    required this.width,
    required this.height,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final accent = warnaGenre(film.genre);
    final path = film.posterPath;
    final hasValidFile =
        path != null && path.isNotEmpty && (kIsWeb || File(path).existsSync());

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: hasValidFile
          ? buildGambarDariPath(path, width: width, height: height)
          : Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    accent.withValues(alpha: 0.85),
                    accent.withValues(alpha: 0.45),
                  ],
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.movie_creation_outlined,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
    );
  }
}

/// Kartu film reusable untuk ListView Daftar Film dengan dukungan Hero animation, tombol Edit/Delete, dan gesture CRUD.
class KartuFilm extends StatelessWidget {
  final Film film;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onDoubleTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const KartuFilm({
    super.key,
    required this.film,
    required this.onTap,
    required this.onLongPress,
    required this.onDoubleTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final genreColor = warnaGenre(film.genre);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        onDoubleTap: onDoubleTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'poster-${film.id}',
                child: PosterFilmWidget(film: film, width: 68, height: 92),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      film.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: genreColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: genreColor.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            film.genre,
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
                              size: 16,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              film.rating.toStringAsFixed(1),
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            formatTanggal(film.tglTonton),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (film.catatan.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        film.catatan,
                        maxLines: 1,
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
                  if (onEdit != null)
                    IconButton(
                      tooltip: 'Edit Film',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      onPressed: onEdit,
                    ),
                  if (onDelete != null)
                    IconButton(
                      tooltip: 'Hapus Film',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: Colors.red.shade600,
                      ),
                      onPressed: onDelete,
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
