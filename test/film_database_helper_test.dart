// Unit test operasi CRUD dan persistensi SQLite pada FilmDatabaseHelper (Modul 11).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mymovielist/helpers/film_database_helper.dart';
import 'package:mymovielist/models/film.dart';
import 'package:mymovielist/models/lokasi_nonton.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;
  late String dbPath;
  late FilmDatabaseHelper helper;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('mymovielist_sqlite_test_');
    dbPath = p.join(tempDir.path, 'test_films.db');
    helper = FilmDatabaseHelper(customPath: dbPath, seedInitialData: false);
  });

  tearDown(() async {
    await helper.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('Pengujian FilmDatabaseHelper (SQLite CRUD)', () {
    test(
      'addItem dan readItem menyimpan serta membaca film dengan benar',
      () async {
        final film1 = Film(
          id: 'f-1',
          judul: 'Dune: Part Two',
          genre: 'Sci-Fi',
          rating: 9.2,
          tglTonton: DateTime(2026, 12, 10),
          catatan: 'Sinematografi gurun spektakuler',
        );
        final film2 = Film(
          id: 'f-2',
          judul: 'Oppenheimer',
          genre: 'Drama',
          rating: 9.0,
          tglTonton: DateTime(2026, 12, 15),
          catatan: 'Drama biografi yang intens',
        );

        await helper.addItem(film1);
        await helper.addItem(film2);

        final hasil = await helper.readItem();
        expect(hasil.length, 2);
        // Urut tgl_tonton DESC -> Oppenheimer lebih baru
        expect(hasil[0].id, 'f-2');
        expect(hasil[0].judul, 'Oppenheimer');
        expect(hasil[1].id, 'f-1');
        expect(hasil[1].rating, 9.2);
      },
    );

    test('updateItem hanya mengubah film dengan ID yang dipilih', () async {
      final film1 = Film(
        id: 'f-1',
        judul: 'Film Lama',
        genre: 'Action',
        rating: 7.0,
        tglTonton: DateTime(2026, 12, 1),
        catatan: 'Catatan lama',
      );
      final film2 = Film(
        id: 'f-2',
        judul: 'Film Lain',
        genre: 'Comedy',
        rating: 8.0,
        tglTonton: DateTime(2026, 12, 2),
        catatan: 'Tetap sama',
      );

      await helper.addItem(film1);
      await helper.addItem(film2);

      await helper.updateItem(
        film1.copyWith(
          judul: 'Film Baru',
          rating: 8.5,
          catatan: 'Catatan baru',
          posterPath: '/local/poster.jpg',
        ),
      );

      final hasil = await helper.readItem();
      final updated = hasil.firstWhere((f) => f.id == 'f-1');
      final untouched = hasil.firstWhere((f) => f.id == 'f-2');

      expect(updated.judul, 'Film Baru');
      expect(updated.rating, 8.5);
      expect(updated.posterPath, '/local/poster.jpg');
      expect(untouched.judul, 'Film Lain');
      expect(untouched.rating, 8.0);
    });

    test('deleteItem hanya menghapus film dengan ID yang dipilih', () async {
      final film1 = Film(
        id: 'f-1',
        judul: 'Film Hapus',
        genre: 'Horror',
        rating: 6.5,
        tglTonton: DateTime(2026, 12, 1),
        catatan: '',
      );
      final film2 = Film(
        id: 'f-2',
        judul: 'Film Bertahan',
        genre: 'Drama',
        rating: 8.8,
        tglTonton: DateTime(2026, 12, 5),
        catatan: '',
      );

      await helper.addItem(film1);
      await helper.addItem(film2);

      await helper.deleteItem('f-1');

      final hasil = await helper.readItem();
      expect(hasil.length, 1);
      expect(hasil.first.id, 'f-2');
      expect(hasil.first.judul, 'Film Bertahan');
    });

    test(
      'data tetap tersimpan setelah database ditutup dan dibuka kembali',
      () async {
        final film = Film(
          id: 'persist-1',
          judul: 'Spirited Away',
          genre: 'Drama',
          rating: 9.5,
          tglTonton: DateTime(2026, 12, 20),
          catatan: 'Animasi klasik favorit',
        );

        await helper.addItem(film);
        await helper.close();

        // Buka ulang dengan instance helper baru pada path yang sama (simulasi restart app)
        final helperBaru = FilmDatabaseHelper(
          customPath: dbPath,
          seedInitialData: false,
        );
        final hasil = await helperBaru.readItem();
        await helperBaru.close();

        expect(hasil.length, 1);
        expect(hasil.first.id, 'persist-1');
        expect(hasil.first.judul, 'Spirited Away');
        expect(hasil.first.rating, 9.5);
      },
    );

    test('addLokasi, readLokasi, deleteLokasi, dan persistensi tabel lokasi_nonton', () async {
      final lokasi = LokasiNonton(
        id: 'loc-1',
        filmId: 'f-1',
        filmJudul: 'Interstellar',
        namaTempat: 'CGV PVJ Bandung',
        address: 'Jl. Sukajadi No. 137-139, Bandung',
        latitude: -6.8898,
        longitude: 107.5957,
        createdAt: DateTime(2026, 12, 22),
      );

      await helper.addLokasi(lokasi);
      await helper.close();

      final helperBaru = FilmDatabaseHelper(
        customPath: dbPath,
        seedInitialData: false,
      );
      final tersimpan = await helperBaru.readLokasi();
      expect(tersimpan.length, 1);
      expect(tersimpan.first.namaTempat, 'CGV PVJ Bandung');
      expect(tersimpan.first.filmJudul, 'Interstellar');
      expect(tersimpan.first.latitude, closeTo(-6.8898, 0.0001));

      await helperBaru.deleteLokasi('loc-1');
      expect(await helperBaru.readLokasi(), isEmpty);
      await helperBaru.close();
    });
  });
}
