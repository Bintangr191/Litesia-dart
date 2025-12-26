import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../pages/home/home_page.dart';
import '../pages/media_page.dart';
import '../pages/messages_page.dart';
import '../pages/auth/profile_page.dart';

class RootLayout extends StatefulWidget {
  const RootLayout({Key? key}) : super(key: key);

  @override
  State<RootLayout> createState() => _RootLayoutState();
}

class _RootLayoutState extends State<RootLayout> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  String _username = 'Pengguna';
  String _email = 'email@contoh.com';
  String? _profilePath; // path foto profil

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? 'Pengguna';
      _email = prefs.getString('email') ?? 'email@contoh.com';
      _profilePath = prefs.getString('profile_image'); // path foto profil
    });
  }

  void _goToPage(int index) {
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    Navigator.of(context).maybePop();
  }

  Widget _drawerItem(IconData icon, String title, int index) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: _currentIndex == index,
      onTap: () => _goToPage(index),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.indigo),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    backgroundImage: _profilePath != null
                        ? FileImage(File(_profilePath!))
                        : null,
                    child: _profilePath == null
                        ? const Icon(Icons.person,
                            size: 36, color: Colors.indigo)
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(_username,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  Text(_email, style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            _drawerItem(Icons.home, "Home", 0),
            _drawerItem(Icons.video_library, "Media", 1),
            _drawerItem(Icons.message, "Pesan", 2),
            _drawerItem(Icons.person, "Profil", 3),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.all(12.0),
              child: Text('Versi 1.0 • Tugas Flutter',
                  style: TextStyle(color: Colors.grey)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (i) => _goToPage(i),
      selectedItemColor: Colors.indigo,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.video_library), label: 'Media'),
        BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Pesan'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      appBar: AppBar(
        title: Text(['Home', 'Media', 'Pesan', 'Profil'][_currentIndex]),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (i) => setState(() => _currentIndex = i),
        children: [
          const HomePage(),
          MediaPage(username: _username),
          MessagesPage(username: _username),
          ProfilePage(
            onProfileChanged: (path) {
              setState(() {
                _profilePath = path;
              });
            },
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }
}