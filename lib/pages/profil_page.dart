// Halaman Tab Profil berisi form biodata mahasiswa (4 TextField dengan icon prefix + tombol Simpan) dan switch Dark Mode.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final TextEditingController _namaController = TextEditingController(
    text: 'Veryandra Putra Peztaria',
  );
  final TextEditingController _nimController = TextEditingController(
    text: '103082400042',
  );
  final TextEditingController _kelasController = TextEditingController(
    text: 'SE-07-02',
  );
  final TextEditingController _emailController = TextEditingController(
    text: 'veryandra@student.telkomuniversity.ac.id',
  );

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _kelasController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _simpanProfil() {
    final c = Get.find<FilmController>();
    final nama = _namaController.text.trim();
    final nim = _nimController.text.trim();

    if (nama.isEmpty || nim.isEmpty) {
      c.tampilkanErrorValidasi('Nama Lengkap dan NIM tidak boleh kosong.');
      return;
    }

    Get.snackbar(
      'Profil Tersimpan',
      'Biodata $nama ($nim) berhasil diperbarui.',
      backgroundColor: Colors.teal.shade700,
      colorText: Colors.white,
      icon: const Icon(Icons.person_pin_rounded, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: CircleAvatar(
                radius: 42,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(
                  Icons.person_rounded,
                  size: 46,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Biodata Mahasiswa',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _namaController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nimController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'NIM',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _kelasController,
                      decoration: const InputDecoration(
                        labelText: 'Kelas',
                        prefixIcon: Icon(Icons.class_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _simpanProfil,
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Simpan'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Dark Mode Toggle via GetX (Bonus X.3)
            Card(
              child: Obx(
                () => SwitchListTile(
                  secondary: Icon(
                    c.isDarkMode.value
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                  ),
                  title: const Text('Mode Gelap'),
                  subtitle: const Text('Ubah tampilan tema terang / gelap'),
                  value: c.isDarkMode.value,
                  onChanged: c.toggleDarkMode,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
