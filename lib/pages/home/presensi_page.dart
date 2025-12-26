import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PresensiPage extends StatefulWidget {
  final String username;
  const PresensiPage({super.key, required this.username});

  @override
  State<PresensiPage> createState() => _PresensiPageState();
}

class _PresensiPageState extends State<PresensiPage> {
  List<Map<String, dynamic>> _mataKuliahDiambil = [];
  Map<String, bool> _kehadiran = {}; // true = hadir, false = tidak hadir
  bool _disimpan = false;

  @override
  void initState() {
    super.initState();
    _loadKrs();
    _loadPresensi();
  }

  // Load mata kuliah yang diambil dari SharedPreferences
  Future<void> _loadKrs() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'krs_${widget.username}';
    final List<String> krsSaved = prefs.getStringList(key) ?? [];

    // Dummy data lengkap seperti Ambil KRS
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
        'dosen': 'dsn uji coba 2',
        'hari': 'Senin',
        'jamMulai': '10:00',
        'jamSelesai': '12:00',
      },
      {
        'no': 3,
        'ruangan': 'R103',
        'nama': 'Interaksi Manusia dan Komputer',
        'sks': 2,
        'dosen': 'dsn uji coba 3',
        'hari': 'Selasa',
        'jamMulai': '08:00',
        'jamSelesai': '10:00',
      },
      {
        'no': 4,
        'ruangan': 'R104',
        'nama': 'Kewarganegaraan',
        'sks': 2,
        'dosen': 'dsn uji coba 4',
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

  // Load kehadiran dari SharedPreferences
  Future<void> _loadPresensi() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'presensi_${widget.username}';
    final Map<String, bool> presensiSaved = {};

    final savedList = prefs.getStringList(key) ?? [];
    for (var s in savedList) {
      final split = s.split('|');
      if (split.length == 2) {
        presensiSaved[split[0]] = split[1] == 'true';
      }
    }

    setState(() {
      _kehadiran = presensiSaved;
      _disimpan = true; // menandai sudah pernah disimpan
    });
  }

  // Toggle hadir/tidak hadir sebelum disimpan
  void _toggleKehadiran(String matkul) {
    if (_disimpan) return; // jika sudah disimpan, disable toggle
    setState(() {
      _kehadiran[matkul] = !(_kehadiran[matkul] ?? false);
    });
  }

  // Simpan presensi ke SharedPreferences
  Future<void> _simpanPresensi() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'presensi_${widget.username}';

    final List<String> saveList = _kehadiran.entries
        .map((e) => '${e.key}|${e.value}')
        .toList();

    await prefs.setStringList(key, saveList);

    setState(() {
      _disimpan = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Presensi berhasil disimpan!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Presensi'),
        backgroundColor: Colors.green,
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
                final hadir = _kehadiran[matkul['nama']] ?? false;
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      matkul['nama'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      'No: ${matkul['no']}, Ruangan: ${matkul['ruangan']}\nSKS: ${matkul['sks']}, Dosen: ${matkul['dosen']}\nhari: ${matkul['hari'].toString().toUpperCase()}, ${matkul['jamMulai']} - ${matkul['jamSelesai']}',
                      style: const TextStyle(height: 1.4),
                    ),
                    trailing: Checkbox(
                      value: hadir,
                      onChanged: _disimpan
                          ? null
                          : (val) => _toggleKehadiran(matkul['nama']),
                      activeColor: hadir ? Colors.green : Colors.grey,
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _simpanPresensi,
        label: const Text('Simpan Presensi'),
        icon: const Icon(Icons.save),
        backgroundColor: Colors.green,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}