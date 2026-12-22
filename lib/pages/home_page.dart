// Halaman kerangka utama dengan BottomNavigationBar 3 tab dan IndexedStack agar state tab tetap terjaga.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'beranda_page.dart';
import 'film_list_page.dart';
import 'profil_page.dart';
import 'rekomendasi_page.dart';
import 'watchlist_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final tabAktif = 0.obs;

    const halaman = <Widget>[
      BerandaPage(),
      FilmListPage(),
      RekomendasiPage(),
      WatchlistPage(),
      ProfilPage(),
    ];

    return Obx(
      () => Scaffold(
        body: IndexedStack(index: tabAktif.value, children: halaman),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tabAktif.value,
          onDestinationSelected: (index) => tabAktif.value = index,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.movie_outlined),
              selectedIcon: Icon(Icons.movie_rounded),
              label: 'Film',
            ),
            NavigationDestination(
              icon: Icon(Icons.public_outlined),
              selectedIcon: Icon(Icons.public_rounded),
              label: 'API',
            ),
            NavigationDestination(
              icon: Icon(Icons.playlist_play_outlined),
              selectedIcon: Icon(Icons.playlist_play_rounded),
              label: 'Watchlist',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
