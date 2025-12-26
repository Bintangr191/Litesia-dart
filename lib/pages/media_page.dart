import 'dart:io';
import 'package:flutter/foundation.dart'; 
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:share_plus/share_plus.dart';

class MediaPage extends StatefulWidget {
  final String username;
  const MediaPage({super.key, required this.username});

  @override
  State<MediaPage> createState() => _MediaPageState();
}

class _MediaPageState extends State<MediaPage> {
  List<Map<String, String>> _mediaList = [];
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _descController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMedia();
  }

  Future<void> _loadMedia() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'media_${widget.username}';
    final List<String> savedList = prefs.getStringList(key) ?? [];

    setState(() {
      _mediaList =
          savedList.map((s) => Map<String, String>.from(jsonDecode(s))).toList();
    });
  }

  Future<void> _saveMedia() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'media_${widget.username}';
    final List<String> saveList = _mediaList.map((m) => jsonEncode(m)).toList();
    await prefs.setStringList(key, saveList);
  }

  Future<void> _addMedia() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    _descController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Deskripsi'),
        content: TextField(
          controller: _descController,
          decoration: const InputDecoration(hintText: 'Deskripsi foto...'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _descController.clear();
              Navigator.pop(context);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _mediaList.insert(0, {
                  'path': image.path,
                  'desc': _descController.text,
                });
              });
              _descController.clear();
              _saveMedia();
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _editDesc(int index) {
    _descController.text = _mediaList[index]['desc'] ?? '';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Deskripsi'),
        content: TextField(
          controller: _descController,
          decoration: const InputDecoration(hintText: 'Deskripsi foto...'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _descController.clear();
              Navigator.pop(context);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _mediaList[index]['desc'] = _descController.text;
              });
              _descController.clear();
              _saveMedia();
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _deleteMedia(int index) {
    setState(() {
      _mediaList.removeAt(index);
    });
    _saveMedia();
  }

  void _shareMedia(int index) async {
    final media = _mediaList[index];
    final path = media['path'];
    final desc = media['desc'] ?? '';

    if (kIsWeb) {
      await Share.share(desc); // fallback share di web
    } else {
      if (path != null && File(path).existsSync()) {
        await Share.shareXFiles([XFile(path)], text: desc);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File tidak ditemukan')),
        );
      }
    }
  }

  void _showFullImage(String path) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: InteractiveViewer(
          child: kIsWeb
              ? Image.network(path)
              : Image.file(File(path)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _mediaList.isEmpty
          ? const Center(child: Text('Belum ada media yang diupload.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _mediaList.length,
              itemBuilder: (context, index) {
                final media = _mediaList[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          GestureDetector(
                            onTap: () => _showFullImage(media['path']!),
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(12)),
                              child: kIsWeb
                                  ? Image.network(
                                      media['path']!,
                                      width: double.infinity,
                                      height: 200,
                                      fit: BoxFit.cover,
                                    )
                                  : Image.file(
                                      File(media['path']!),
                                      width: double.infinity,
                                      height: 200,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: CircleAvatar(
                              backgroundColor: Colors.white,
                              radius: 24,
                              child: PopupMenuButton<String>(
                                icon: const Icon(Icons.more_vert,
                                    color: Colors.black, size: 20),
                                onSelected: (value) {
                                  if (value == 'edit') _editDesc(index);
                                  else if (value == 'delete') _deleteMedia(index);
                                  else if (value == 'share') _shareMedia(index);
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                      value: 'edit', child: Text('Edit')),
                                  PopupMenuItem(
                                      value: 'delete', child: Text('Hapus')),
                                  PopupMenuItem(
                                      value: 'share', child: Text('Share')),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          media['desc'] ?? '',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addMedia,
        child: const Icon(Icons.add),
      ),
    );
  }
}