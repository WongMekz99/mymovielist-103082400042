// Model data RekomendasiFilm untuk komunikasi REST API (mockapi.io) pada Modul 12.

class RekomendasiFilm {
  final String id;
  final String judul;
  final String genre;
  final double rating;
  final String tahun;
  final String sinopsis;

  const RekomendasiFilm({
    required this.id,
    required this.judul,
    required this.genre,
    required this.rating,
    required this.tahun,
    required this.sinopsis,
  });

  /// Membuat salinan RekomendasiFilm dengan perubahan field tertentu.
  RekomendasiFilm copyWith({
    String? id,
    String? judul,
    String? genre,
    double? rating,
    String? tahun,
    String? sinopsis,
  }) {
    return RekomendasiFilm(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      genre: genre ?? this.genre,
      rating: rating ?? this.rating,
      tahun: tahun ?? this.tahun,
      sinopsis: sinopsis ?? this.sinopsis,
    );
  }

  /// Parsing JSON dari respons REST API mockapi.io.
  factory RekomendasiFilm.fromJson(Map<String, dynamic> json) {
    final rawRating = json['rating'];
    double parsedRating = 0.0;
    if (rawRating is num) {
      parsedRating = rawRating.toDouble();
    } else if (rawRating is String) {
      parsedRating = double.tryParse(rawRating) ?? 0.0;
    }

    return RekomendasiFilm(
      id: (json['id'] ?? '').toString(),
      judul: (json['judul'] ?? '').toString(),
      genre: (json['genre'] ?? 'Action').toString(),
      rating: parsedRating.clamp(0.0, 10.0),
      tahun: (json['tahun'] ?? '').toString(),
      sinopsis: (json['sinopsis'] ?? '').toString(),
    );
  }

  /// Serialisasi ke JSON untuk request POST/PUT ke mockapi.io.
  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'genre': genre,
      'rating': rating,
      'tahun': tahun,
      'sinopsis': sinopsis,
    };
  }
}
