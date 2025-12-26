import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AmbilKrsPage extends StatefulWidget {
  final String username;
  const AmbilKrsPage({super.key, required this.username});

  @override
  State<AmbilKrsPage> createState() => _AmbilKrsPageState();
}

class _AmbilKrsPageState extends State<AmbilKrsPage> {
  final List<Map<String, dynamic>> _mataKuliah = [
    {
      'no': 1,
      'nama': 'Pemrograman Web',
      'ruangan': 'R101',
      'sks': 3,
      'dosen': 'Dsn uji coba 1',
      'hari': 'Senin',
      'jamMulai': '08:00',
      'jamSelesai': '10:00',
      'dipilih': false,
      'diambil': false,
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
      'dipilih': false,
      'diambil': false,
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
      'dipilih': false,
      'diambil': false,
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
      'dipilih': false,
      'diambil': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadKrs();
  }

  Future<void> _loadKrs() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'krs_${widget.username}';
    final List<String>? krsSaved = prefs.getStringList(key);

    if (krsSaved != null) {
      setState(() {
        for (var matkul in _mataKuliah) {
          if (krsSaved.contains(matkul['nama'])) {
            matkul['diambil'] = true;
            matkul['dipilih'] = false;
          }
        }
      });
    }
  }

  Future<void> _simpanKrs() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'krs_${widget.username}';

    final selected = _mataKuliah
        .where((m) => m['dipilih'] == true)
        .map<String>((m) => m['nama'] as String)
        .toList();

    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada mata kuliah yang dipilih!'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final List<String> currentKrs = prefs.getStringList(key) ?? [];
    currentKrs.addAll(selected.where((s) => !currentKrs.contains(s)));
    await prefs.setStringList(key, currentKrs);

    setState(() {
      for (var matkul in _mataKuliah) {
        if (selected.contains(matkul['nama'])) {
          matkul['diambil'] = true;
          matkul['dipilih'] = false;
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('KRS berhasil disimpan: ${selected.join(', ')}'),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ambil KRS'),
        backgroundColor: Colors.indigo,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('No')),
              DataColumn(label: Text('Ruangan')),
              DataColumn(label: Text('Mata Kuliah')),
              DataColumn(label: Text('Dosen')),
              DataColumn(label: Text('SKS')),
              DataColumn(label: Text('Hari')),
              DataColumn(label: Text('Jam Mulai')),
              DataColumn(label: Text('Jam Selesai')),
              DataColumn(label: Text('Ambil')),
            ],
            rows: _mataKuliah.map((matkul) {
              return DataRow(
                cells: [
                  DataCell(Text(matkul['no'].toString())),
                  DataCell(Text(matkul['ruangan'])),
                  DataCell(Text(matkul['nama'])),
                  DataCell(Text(matkul['dosen'])),
                  DataCell(Text(matkul['sks'].toString())),
                  DataCell(Text(matkul['hari'])),
                  DataCell(Text(matkul['jamMulai'])),
                  DataCell(Text(matkul['jamSelesai'])),
                  DataCell(
                    Center(
                      child: Checkbox(
                        value: matkul['diambil'] ? true : matkul['dipilih'],
                        onChanged: matkul['diambil']
                            ? null
                            : (val) {
                                setState(() {
                                  matkul['dipilih'] = val;
                                });
                              },
                        activeColor:
                            matkul['diambil'] ? Colors.grey : Colors.green,
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _simpanKrs,
        label: const Text('Simpan KRS'),
        icon: const Icon(Icons.save),
        backgroundColor: Colors.indigo,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}