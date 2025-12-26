import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JadwalKuliahPage extends StatefulWidget {
  final String username;
  const JadwalKuliahPage({super.key, required this.username});

  @override
  State<JadwalKuliahPage> createState() => _JadwalKuliahPageState();
}

class _JadwalKuliahPageState extends State<JadwalKuliahPage> {
  List<Map<String, dynamic>> _mataKuliahDiambil = [];

  @override
  void initState() {
    super.initState();
    _loadKrs();
  }

  Future<void> _loadKrs() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'krs_${widget.username}';
    final List<String> krsSaved = prefs.getStringList(key) ?? [];

    // Ambil data seperti AmbilKRS (bisa ambil dari SharedPreferences jika sudah ada)
    final List<Map<String, dynamic>> semuaMatkul = [
      {
        'no': 1,
        'nama': 'Pemrograman Web',
        'ruangan': 'R101',
        'sks': 3,
        'dosen':  'Dsn uji coba 1',
        'hari': 'Senin',
        'jamMulai': '08:00',
        'jamSelesai': '10:00',
      },
      {
        'no': 2,
        'nama': 'Basis Data',
        'ruangan': 'R102',
        'sks': 3,
        'dosen': 'Dsn uji coba 2',
        'hari': 'Senin',
        'jamMulai': '10:00',
        'jamSelesai': '12:00',
      },
      {
        'no': 3,
        'nama': 'Interaksi Manusia dan Komputer',
        'ruangan': 'R103',
        'sks': 2,
        'dosen': 'Dsn uji coba 3',
        'hari': 'Selasa',
        'jamMulai': '08:00',
        'jamSelesai': '10:00',
      },
      {
        'no': 4,
        'nama': 'Kewarganegaraan',
        'ruangan': 'R104',
        'sks': 2,
        'dosen': 'Dsn uji coba 4',
        'hari': 'Rabu',
        'jamMulai': '08:00',
        'jamSelesai': '10:00',
      },
    ];

    setState(() {
      _mataKuliahDiambil = semuaMatkul
          .where((m) => krsSaved.contains(m['nama']))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Kuliah'),
        backgroundColor: Colors.purple,
        centerTitle: true,
      ),
      body: _mataKuliahDiambil.isEmpty
          ? const Center(
              child: Text(
                'Belum ada mata kuliah yang diambil.',
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _mataKuliahDiambil.length,
              itemBuilder: (context, index) {
                final matkul = _mataKuliahDiambil[index];
                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      // gradient: LinearGradient(
                      //   colors: [Colors.white],
                      //   begin: Alignment.topLeft,
                      //   end: Alignment.bottomRight,
                      // ),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${matkul['nama']}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.class_, size: 16, color: Colors.grey[700]),
                        const SizedBox(width: 4),
                        Text('No: ${matkul['no']}'),
                        const SizedBox(width: 16),
                        Icon(Icons.room, size: 16, color: Colors.grey[700]),
                        const SizedBox(width: 4),
                        Text('Ruangan: ${matkul['ruangan']}'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.person, size: 16, color: Colors.grey[700]),
                        const SizedBox(width: 4),
                        Text('Dosen: ${matkul['dosen']}'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 16, color: Colors.grey[700]),
                        const SizedBox(width: 4),
                        Text('${matkul['hari']}, ${matkul['jamMulai']} - ${matkul['jamSelesai']}'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.credit_score, size: 16, color: Colors.grey[700]),
                        const SizedBox(width: 4),
                        Text('SKS: ${matkul['sks']}'),
                      ],
                    ),
                  ],
                  ),
                  ),
                );
              },
            ),
    );
  }
}