import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RevisiKrsPage extends StatefulWidget {
  final String username;
  const RevisiKrsPage({super.key, required this.username});

  @override
  State<RevisiKrsPage> createState() => _RevisiKrsPageState();
}

class _RevisiKrsPageState extends State<RevisiKrsPage> {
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

    // Dummy data lengkap (sesuaikan Ambil KRS)
    final List<Map<String, dynamic>> semuaMatkul = [
      {
        'no': 1,
        'ruangan': 'R101',
        'nama': 'Pemrograman Web',
        'sks': 3,
        'dosen': 'Dsn uji coba 1',
        'hari': 'Senin',
        'jamMulai': '08:00',
        'jamSelesai': '10:00',
      },
      {
        'no': 2,
        'ruangan': 'R102',
        'nama': 'Basis Data',
        'sks': 3,
        'dosen': 'Dsn uji coba 2',
        'hari': 'Senin',
        'jamMulai': '10:00',
        'jamSelesai': '12:00',
      },
      {
        'no': 3,
        'ruangan': 'R103',
        'nama': 'Interaksi Manusia dan Komputer',
        'sks': 2,
        'dosen': 'Dsn uji coba 3',
        'hari': 'Selasa',
        'jamMulai': '08:00',
        'jamSelesai': '10:00',
      },
      {
        'no': 4,
        'ruangan': 'R104',
        'nama': 'Kewarganegaraan',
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

  Future<void> _batalAmbil(String nama) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'krs_${widget.username}';
    final List<String> currentKrs = prefs.getStringList(key) ?? [];

    currentKrs.remove(nama);
    await prefs.setStringList(key, currentKrs);

    _loadKrs();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Mata kuliah "$nama" dibatalkan.'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Revisi KRS'),
        backgroundColor: Colors.orange,
        centerTitle: true,
      ),
      body: _mataKuliahDiambil.isEmpty
          ? const Center(
              child: Text('Belum ada mata kuliah yang diambil.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _mataKuliahDiambil.length,
              itemBuilder: (context, index) {
                final matkul = _mataKuliahDiambil[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      '${matkul['nama']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      'No: ${matkul['no']}, Ruangan: ${matkul['ruangan']}\n'
                      'SKS: ${matkul['sks']}, Dosen: ${matkul['dosen']}\n'
                      'Hari: ${matkul['hari']}, Jam: ${matkul['jamMulai']} - ${matkul['jamSelesai']}',
                      style: const TextStyle(height: 1.4),
                    ),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () => _batalAmbil(matkul['nama']),
                      child: const Text('Batal Ambil'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}