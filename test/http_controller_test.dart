// Unit test HttpController (Modul 12) menggunakan MockClient untuk memverifikasi CRUD dan validasi status 2xx.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mymovielist/controllers/http_controller.dart';
import 'package:mymovielist/models/rekomendasi_film.dart';

void main() {
  group('Pengujian HttpController (REST API mockapi.io)', () {
    test(
      'fetchAll berhasil memuat daftar rekomendasi pada status 200',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.method, 'GET');
          return http.Response(
            jsonEncode([
              {
                'id': '1',
                'judul': 'Inception',
                'genre': 'Sci-Fi',
                'rating': 9.0,
                'tahun': '2010',
                'sinopsis': 'Mimpi dalam mimpi.',
              },
            ]),
            200,
          );
        });

        final controller = HttpController(
          client: mockClient,
          showFeedback: false,
        );
        final ok = await controller.fetchAll();

        expect(ok, isTrue);
        expect(controller.errorMessage.value, isEmpty);
        expect(controller.daftarRekomendasi.length, 1);
        expect(controller.daftarRekomendasi.first.judul, 'Inception');
        controller.onClose();
      },
    );

    test(
      'fetchAll gagal pada status non-2xx (500) dan mengisi errorMessage',
      () async {
        final mockClient = MockClient((request) async {
          return http.Response('Internal Server Error', 500);
        });

        final controller = HttpController(
          client: mockClient,
          showFeedback: false,
        );
        final ok = await controller.fetchAll();

        expect(ok, isFalse);
        expect(controller.errorMessage.value, contains('500'));
        expect(controller.daftarRekomendasi, isEmpty);
        controller.onClose();
      },
    );

    test('addRekomendasi, updateRekomendasi, dan deleteRekomendasi bekerja pada 2xx', () async {
      final mockClient = MockClient((request) async {
        if (request.method == 'POST') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(jsonEncode({'id': '10', ...body}), 201);
        }
        if (request.method == 'PUT') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(jsonEncode({'id': '10', ...body}), 200);
        }
        if (request.method == 'DELETE') {
          return http.Response('{}', 200);
        }
        return http.Response('Not Found', 404);
      });

      final controller = HttpController(
        client: mockClient,
        showFeedback: false,
      );

      final added = await controller.addRekomendasi(
        const RekomendasiFilm(
          id: '',
          judul: 'Dune',
          genre: 'Sci-Fi',
          rating: 8.5,
          tahun: '2021',
          sinopsis: 'Planet gurun Arrakis.',
        ),
      );
      expect(added, isTrue);
      expect(controller.daftarRekomendasi.length, 1);
      expect(controller.daftarRekomendasi.first.id, '10');

      final updated = await controller.updateRekomendasi(
        controller.daftarRekomendasi.first.copyWith(
          judul: 'Dune: Part Two',
          rating: 9.2,
        ),
      );
      expect(updated, isTrue);
      expect(controller.daftarRekomendasi.first.judul, 'Dune: Part Two');
      expect(controller.daftarRekomendasi.first.rating, 9.2);

      final deleted = await controller.deleteRekomendasi('10');
      expect(deleted, isTrue);
      expect(controller.daftarRekomendasi, isEmpty);
      controller.onClose();
    });

    test(
      'addRekomendasi mengembalikan false saat server merespons 400',
      () async {
        final mockClient = MockClient((request) async {
          return http.Response('Bad Request', 400);
        });

        final controller = HttpController(
          client: mockClient,
          showFeedback: false,
        );
        final ok = await controller.addRekomendasi(
          const RekomendasiFilm(
            id: '',
            judul: 'Gagal',
            genre: 'Drama',
            rating: 5.0,
            tahun: '2026',
            sinopsis: '',
          ),
        );

        expect(ok, isFalse);
        expect(controller.daftarRekomendasi, isEmpty);
        controller.onClose();
      },
    );
  });
}
