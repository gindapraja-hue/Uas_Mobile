import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'pages/dashboard_page.dart';
import 'pages/profile_page.dart';
import 'pages/list_page.dart';
import 'pages/task_materi_page.dart';
import 'pages/login_screen.dart';
import 'services/auth_service.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isNavVisible = true; // kontrol hide/show bottom nav

  static const Color _navy = Color(0xFF1A237E);

  final List<Widget> _pages = [
    const DashboardPage(),
    ListPage(),
    const TaskMateriPage(),
    const ProfilePage(),
  ];

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  const Icon(Icons.logout, color: Colors.red, size: 20),
            ),
            const SizedBox(width: 12),
            const Text('Keluar',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content:
            const Text('Apakah Anda yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await AuthService.logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  void _showAbout(User? user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _navy.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.school, color: _navy, size: 20),
            ),
            const SizedBox(width: 12),
            const Text('Tentang Aplikasi',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _aboutRow(Icons.apps_rounded, 'Aplikasi',
                'Mobile Programming Hub'),
            const SizedBox(height: 8),
            _aboutRow(Icons.book_rounded, 'Mata Kuliah',
                'Mobile Programming'),
            const SizedBox(height: 8),
            _aboutRow(Icons.person_rounded, 'Akun',
                user?.email ?? '-'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _aboutRow(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: _navy),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: Colors.grey)),
                Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Deteksi arah scroll untuk hide/show bottom nav
  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is UserScrollNotification) {
      final direction = notification.direction;
      if (direction == ScrollDirection.reverse && _isNavVisible) {
        setState(() => _isNavVisible = false);
      } else if (direction == ScrollDirection.forward && !_isNavVisible) {
        setState(() => _isNavVisible = true);
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    // AppBar hanya muncul di tab Profil (index 3)
    final bool isProfileTab = _currentIndex == 3;

    return Scaffold(
      extendBody: true,
      appBar: isProfileTab
          ? AppBar(
              title: const Text(
                'Profil',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    letterSpacing: 0.3),
              ),
              centerTitle: true,
              backgroundColor: _navy,
              foregroundColor: Colors.white,
              elevation: 0,
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF3F51B5), Color(0xFF1A237E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: PopupMenuButton<String>(
                    tooltip: 'Menu',
                    icon: const Icon(
                      Icons.more_vert,
                      color: Colors.white,
                      size: 22,
                    ),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    offset: const Offset(0, 50),
                    onSelected: (value) {
                      if (value == 'logout') _logout();
                      if (value == 'about') _showAbout(user);
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'about',
                        child: Row(children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: _navy.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.info_outline,
                                size: 18, color: _navy),
                          ),
                          const SizedBox(width: 12),
                          const Text('Tentang Aplikasi',
                              style: TextStyle(
                                  fontWeight: FontWeight.w500)),
                        ]),
                      ),
                      const PopupMenuDivider(),
                      PopupMenuItem(
                        value: 'logout',
                        child: Row(children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.logout,
                                size: 18, color: Colors.red),
                          ),
                          const SizedBox(width: 12),
                          const Text('Keluar',
                              style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w500)),
                        ]),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : null,
      // NotificationListener untuk deteksi arah scroll
      body: NotificationListener<ScrollNotification>(
        onNotification: _handleScrollNotification,
        child: _pages[_currentIndex],
      ),
      // Bottom Nav dengan animasi hide/show
      bottomNavigationBar: AnimatedSlide(
        duration: const Duration(milliseconds: 250),
        offset: _isNavVisible ? Offset.zero : const Offset(0, 1.5),
        curve: Curves.easeInOut,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 250),
          opacity: _isNavVisible ? 1.0 : 0.0,
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              child: SalomonBottomBar(
                currentIndex: _currentIndex,
                onTap: (i) => setState(() {
                  _currentIndex = i;
                  _isNavVisible = true; // reset saat ganti tab
                }),
                itemPadding: const EdgeInsets.symmetric(
                    vertical: 10, horizontal: 14),
                items: [
                  SalomonBottomBarItem(
                    icon: const Icon(Icons.dashboard_rounded),
                    title: const Text('Home'),
                    selectedColor: _navy,
                  ),
                  SalomonBottomBarItem(
                    icon: const Icon(Icons.menu_book_rounded),
                    title: const Text('Materi'),
                    selectedColor: const Color(0xFF1565C0),
                  ),
                  SalomonBottomBarItem(
                    icon: const Icon(Icons.task_alt_rounded),
                    title: const Text('Tugas'),
                    selectedColor: const Color(0xFF283593),
                  ),
                  SalomonBottomBarItem(
                    icon: const Icon(Icons.person_rounded),
                    title: const Text('Profil'),
                    selectedColor: const Color(0xFF3949AB),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}