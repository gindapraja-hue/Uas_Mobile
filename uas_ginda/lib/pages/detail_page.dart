import 'package:flutter/material.dart';
import '../models/meeting_model.dart';
import '../widgets/exercise_widgets.dart'; // Import widget latihan

class DetailPage extends StatelessWidget {
  final Meeting meeting;
  const DetailPage({super.key, required this.meeting});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(meeting.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Header
            Row(
              children: [
                Icon(meeting.icon, color: meeting.color, size: 40),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meeting.subtitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text("Tanggal: ${meeting.date}", style: const TextStyle(color: Colors.grey)),
                  ],
                )
              ],
            ),
            const Divider(height: 40),
            const Text("Deskripsi Materi:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text(meeting.content),
            const SizedBox(height: 30),
            
            // Contoh Latihan
            const Text("Contoh Latihan:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.indigo)),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.indigo.shade50),
              ),
              child: _getExerciseWidget(context, meeting.title),
            ),
          ],
        ),
      ),
    );
  }

  // Logika untuk memilih widget mana yang muncul
  // ... (bagian atas tetap sama)

  Widget _getExerciseWidget(BuildContext context, String title) {
    switch (title) {
      case "Pertemuan 3": 
        return const ExerciseP3(); // Panggil widget stateful
      case "Pertemuan 4": 
        // Untuk dialog tetap bisa pakai fungsi sederhana atau panggil widget baru
        return Center(
          child: ElevatedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Info"),
                  content: const Text("Ini materi Dialog (Pertemuan 4)"),
                  actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Tutup"))],
                ),
              );
            }, 
            child: const Text("Buka Dialog"),
          ),
        );
      case "Pertemuan 5": 
        return SizedBox(
          height: 150,
          child: ListView.builder(
            itemCount: 5,
            itemBuilder: (context, i) => ListTile(title: Text("Contoh List ke-$i")),
          ),
        );
      case "Pertemuan 6": 
        return const ExerciseP6(); // Panggil widget stateful
      case "Pertemuan 7": 
        return const ExerciseP7(); // Panggil widget stateful hobi
      default: 
        return const Center(child: Text("Materi Basic UI"));
    }
  }
}