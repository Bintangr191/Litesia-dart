import 'package:flutter/material.dart';
import 'ambil_krs_page.dart';
import 'revisi_krs_page.dart';
import 'presensi_page.dart';
import 'jadwal_kuliah_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      {
        'icon': Icons.assignment_add,
        'title': 'Ambil KRS',
        'subtitle': 'Pilih dan ambil mata kuliah semester ini',
        'color': Colors.indigo,
        'page': const AmbilKrsPage(username: '',),
      },
      {
        'icon': Icons.edit_document,
        'title': 'Revisi KRS',
        'subtitle': 'Ubah atau perbaiki KRS yang sudah diambil',
        'color': Colors.orange,
        'page': const RevisiKrsPage(username: '',),
      },
      {
        'icon': Icons.people_alt,
        'title': 'Presensi',
        'subtitle': 'Lihat dan isi kehadiran kuliah',
        'color': Colors.green,
        'page': const PresensiPage(username: '',),
      },
      {
        'icon': Icons.calendar_month,
        'title': 'Jadwal Kuliah',
        'subtitle': 'Cek jadwal kuliah semester ini',
        'color': Colors.purple,
        'page': const JadwalKuliahPage(username: '',),
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      // appBar: AppBar(
      //   title: const Text('Home'),
      //   centerTitle: true,
      //   backgroundColor: Colors.indigo,
      //   elevation: 0,
      // ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: menuItems.length,
          itemBuilder: (context, index) {
            final item = menuItems[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => item['page']),
                );
              },
              child: Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: item['color'].withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          item['icon'],
                          color: item['color'],
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['title'],
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(
                              item['subtitle'],
                              style: const TextStyle(
                                  color: Colors.black54, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}