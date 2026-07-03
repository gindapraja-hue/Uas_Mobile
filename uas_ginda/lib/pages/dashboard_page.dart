import 'package:flutter/material.dart';
import 'package:cherry_toast/cherry_toast.dart';
import 'package:cherry_toast/resources/arrays.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // State untuk menyimpan nilai penilaian (Iya/Tidak)
  bool _isResponsive = false;
  bool _isUserFriendly = false;
  bool _isComplete = false;

  // Fungsi untuk menampilkan Alert Dialog Konfirmasi
  void _showConfirmDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text("Simpan Penilaian?"),
          content: const Text("Apakah Anda yakin data yang diisi sudah sesuai?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A237E)),
              onPressed: () {
                Navigator.pop(context); // Tutup Dialog
                _showSuccessToast(); // Tampilkan Toast
              },
              child: const Text("Ya, Simpan", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // Fungsi menampilkan Cherry Toast
  void _showSuccessToast() {
    CherryToast.success(
      title: const Text("Berhasil", style: TextStyle(fontWeight: FontWeight.bold)),
      displayIcon: false,
      description: const Text("Penilaian berhasil disimpan, terimakasih!"),
      animationType: AnimationType.fromRight,
      animationDuration: const Duration(milliseconds: 1000),
      autoDismiss: true,
    ).show(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Modern Header Banner ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 25),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF3F51B5), Color(0xFF1A237E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("Halo, Ginda!", style: TextStyle(color: Colors.white70, fontSize: 14)),
                      SizedBox(height: 2),
                      Text("Selamat Datang", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      SizedBox(height: 5),
                      Text("Mobile Programming", style: TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                  const CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.person, color: Colors.white, size: 25),
                  )
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),
                  
                  // --- Tambahan: Widget Progress (Agar tidak polos) ---
                  const Text("Progress Kuliah", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [Text("Materi Flutter"), Text("75%")],
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: 0.75,
                          backgroundColor: Colors.grey.shade200,
                          color: Colors.orange,
                          minHeight: 8,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),
                  const Text("Ringkasan Belajar", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildCompactInfoCard(Icons.menu_book_rounded, "7 Materi", Colors.blue),
                      _buildCompactInfoCard(Icons.task_alt_rounded, "7 Tugas", Colors.green),
                    ],
                  ),

                  const SizedBox(height: 30),
                  const Text("Penilaian Sistem", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  
                  // --- Form Penilaian ---
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        _buildCheckboxRow("Apakah sistem berjalan responsif?", _isResponsive, (val) {
                          setState(() => _isResponsive = val!);
                        }),
                        _buildCheckboxRow("Apakah tampilan mudah digunakan?", _isUserFriendly, (val) {
                          setState(() => _isUserFriendly = val!);
                        }),
                        _buildCheckboxRow("Apakah fitur sudah lengkap?", _isComplete, (val) {
                          setState(() => _isComplete = val!);
                        }),
                        const Divider(height: 30),
                        SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton.icon(
                            onPressed: _showConfirmDialog,
                            icon: const Icon(Icons.send, size: 18),
                            label: const Text("Simpan Penilaian"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1A237E),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                  const Text("Update Terbaru", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _buildPremiumTipsCard(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckboxRow(String title, bool value, Function(bool?) onChanged) {
    return CheckboxListTile(
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      subtitle: Text(value ? "Status: Iya" : "Status: Tidak", style: TextStyle(fontSize: 11, color: value ? Colors.green : Colors.grey)),
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFF3F51B5),
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  Widget _buildCompactInfoCard(IconData icon, String title, Color color) {
    return IntrinsicWidth(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumTipsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.indigo.shade100),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: Colors.indigo, size: 30),
          const SizedBox(width: 15),
          const Expanded(
            child: Text(
              "Berdoa sebelum melakukan coding agar logika mengalir lancar.",
              style: TextStyle(fontSize: 12, color: Color(0xFF1A237E)),
            ),
          ),
        ],
      ),
    );
  }
}