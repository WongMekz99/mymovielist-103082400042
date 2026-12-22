// Model data Film yang merepresentasikan satu entri film pada katalog MyMovieList.

class Film {
  String id;
  String judul;
  String genre; // Action, Drama, Comedy, Horror, Sci-Fi
  double rating; // 0.0 - 10.0
  DateTime tglTonton;
  String catatan;
  String? posterPath;

  Film({
    required this.id,
    required this.judul,
    required this.genre,
    required this.rating,
    required this.tglTonton,
    required this.catatan,
    this.posterPath,
  });

  /// Membuat salinan objek Film dengan perubahan field tertentu.
  Film copyWith({
    String? id,
    String? judul,
    String? genre,
    double? rating,
    DateTime? tglTonton,
    String? catatan,
    String? posterPath,
  }) {
    return Film(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      genre: genre ?? this.genre,
      rating: rating ?? this.rating,
      tglTonton: tglTonton ?? this.tglTonton,
      catatan: catatan ?? this.catatan,
      posterPath: posterPath ?? this.posterPath,
    );
  }

  /// Mengonversi objek Film menjadi Map untuk disimpan ke tabel SQLite `films`.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'genre': genre,
      'rating': rating,
      'tgl_tonton': tglTonton.toIso8601String(),
      'catatan': catatan,
      'poster_path': posterPath,
    };
  }

  /// Membangun objek Film dari satu baris Map hasil query tabel SQLite `films`.
  factory Film.fromMap(Map<String, dynamic> map) {
    return Film(
      id: map['id'] as String,
      judul: map['judul'] as String,
      genre: map['genre'] as String,
      rating: (map['rating'] as num).toDouble(),
      tglTonton: DateTime.parse(map['tgl_tonton'] as String),
      catatan: (map['catatan'] as String?) ?? '',
      posterPath: map['poster_path'] as String?,
    );
  }
}
