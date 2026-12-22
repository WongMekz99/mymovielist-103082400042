// Helper SQLite (sqflite) untuk mengelola persistensi lokal tabel `films` pada MyMovieList.

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/film.dart';
import '../models/lokasi_nonton.dart';

class FilmDatabaseHelper {
  static const String tableName = 'films';
  static const String lokasiTableName = 'lokasi_nonton';
  static const String _defaultDbName = 'mymovielist.db';

  final String? customPath;
  final bool seedInitialData;
  Database? _database;

  FilmDatabaseHelper({this.customPath, this.seedInitialData = true});

  /// Membuka atau mengembalikan instance database SQLite `mymovielist.db`.
  Future<Database> db() async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    final dbPath =
        customPath ?? p.join(await getDatabasesPath(), _defaultDbName);

    _database = await openDatabase(
      dbPath,
      version: 2,
      onCreate: (database, version) async {
        await createTable(database);
        await createLokasiTable(database);
        if (seedInitialData) {
          await _seedSampleFilms(database);
        }
      },
      onUpgrade: (database, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await createLokasiTable(database);
        }
      },
    );

    return _database!;
  }

  /// Membuat tabel `films` sesuai domain aplikasi MyMovieList.
  Future<void> createTable(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS $tableName (
        id TEXT PRIMARY KEY,
        judul TEXT NOT NULL,
        genre TEXT NOT NULL,
        rating REAL NOT NULL,
        tgl_tonton TEXT NOT NULL,
        catatan TEXT NOT NULL,
        poster_path TEXT
      )
    ''');
  }

  /// Mengisi data fiktif awal hanya satu kali saat database pertama kali dibuat.
  Future<void> _seedSampleFilms(Database database) async {
    final sampel = [
      Film(
        id: 'film-1',
        judul: 'Interstellar',
        genre: 'Sci-Fi',
        rating: 9.5,
        tglTonton: DateTime(2026, 11, 20),
        catatan: 'Visual lubang hitam dan musik Hans Zimmer benar-benar mengesankan.',
      ),
      Film(
        id: 'film-2',
        judul: 'Parasite',
        genre: 'Drama',
        rating: 9.0,
        tglTonton: DateTime(2026, 11, 28),
        catatan:
            'Alur cerita penuh kejutan dengan kritik sosial yang sangat kuat.',
      ),
      Film(
        id: 'film-3',
        judul: 'John Wick: Chapter 4',
        genre: 'Action',
        rating: 8.5,
        tglTonton: DateTime(2026, 12, 3),
        catatan: 'Koreografi aksi kelas atas dan sinematografi neon yang apik.',
      ),
      Film(
        id: 'film-4',
        judul: 'The Conjuring',
        genre: 'Horror',
        rating: 8.0,
        tglTonton: DateTime(2026, 12, 8),
        catatan: 'Atmosfer tegang konsisten dari awal hingga akhir film.',
      ),
      Film(
        id: 'film-5',
        judul: 'Agak Laen',
        genre: 'Comedy',
        rating: 8.5,
        tglTonton: DateTime(2026, 12, 12),
        catatan: 'Komedi segar dengan chemistry pemain yang natural.',
      ),
    ];

    for (final film in sampel) {
      await database.insert(
        tableName,
        film.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  /// Menambahkan satu data film baru ke tabel `films`.
  Future<int> addItem(Film film) async {
    final database = await db();
    return database.insert(
      tableName,
      film.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Membaca seluruh data film dari tabel `films`, diurutkan dari tanggal tonton terbaru.
  Future<List<Film>> readItem() async {
    final database = await db();
    final rows = await database.query(tableName, orderBy: 'tgl_tonton DESC');
    return rows.map(Film.fromMap).toList();
  }

  /// Memperbarui satu data film berdasarkan `id`.
  Future<int> updateItem(Film film) async {
    final database = await db();
    return database.update(
      tableName,
      film.toMap(),
      where: 'id = ?',
      whereArgs: [film.id],
    );
  }

  /// Menghapus satu data film berdasarkan `id`.
  Future<int> deleteItem(String id) async {
    final database = await db();
    return database.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }

  /// Membuat tabel `lokasi_nonton` untuk menyimpan lokasi bioskop/tempat nonton terhubung dengan film (Modul 14).
  Future<void> createLokasiTable(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS $lokasiTableName (
        id TEXT PRIMARY KEY,
        film_id TEXT,
        film_judul TEXT NOT NULL,
        nama_tempat TEXT NOT NULL,
        address TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  /// Menambahkan satu data lokasi nonton ke tabel `lokasi_nonton`.
  Future<int> addLokasi(LokasiNonton lokasi) async {
    final database = await db();
    return database.insert(
      lokasiTableName,
      lokasi.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Membaca seluruh data lokasi nonton dari tabel `lokasi_nonton`.
  Future<List<LokasiNonton>> readLokasi() async {
    final database = await db();
    final rows = await database.query(
      lokasiTableName,
      orderBy: 'created_at DESC',
    );
    return rows.map(LokasiNonton.fromMap).toList();
  }

  /// Menghapus satu data lokasi nonton berdasarkan `id`.
  Future<int> deleteLokasi(String id) async {
    final database = await db();
    return database.delete(lokasiTableName, where: 'id = ?', whereArgs: [id]);
  }

  /// Menutup koneksi database SQLite.
  Future<void> close() async {
    final database = _database;
    if (database != null && database.isOpen) {
      await database.close();
      _database = null;
    }
  }
}
