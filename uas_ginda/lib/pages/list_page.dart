import 'package:flutter/material.dart';
import '../models/meeting_model.dart';
import 'detail_page.dart';

// ... (import tetap sama)

class ListPage extends StatelessWidget {
  ListPage({super.key});

  final List<Meeting> meetings = [
    Meeting(title: "Pertemuan 2", subtitle: "Hello World", icon: Icons.code, color: Colors.blue, content: "Basic Flutter UI", date: "01 April 2026"),
    Meeting(title: "Pertemuan 3", subtitle: "Form Input", icon: Icons.edit, color: Colors.green, content: "Materi Form & TextField", date: "08 April 2026"),
    Meeting(title: "Pertemuan 4", subtitle: "Dialogs", icon: Icons.warning, color: Colors.orange, content: "Materi Toast & Alert", date: "15 April 2026"),
    Meeting(title: "Pertemuan 5", subtitle: "ListView", icon: Icons.list, color: Colors.purple, content: "Materi Scrollable List", date: "22 April 2026"),
    Meeting(title: "Pertemuan 6", subtitle: "CheckBox", icon: Icons.check_box, color: Colors.teal, content: "Materi Selection Widget", date: "29 April 2026"),
    Meeting(title: "Pertemuan 7", subtitle: "Radio Button", icon: Icons.radio_button_checked, color: Colors.red, content: "Materi Advanced Form", date: "06 Mei 2026"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Materi", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100), // Padding bawah agar tidak tertutup nav
        itemCount: meetings.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = meetings[index];
          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, color: item.color),
              ),
              title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("${item.subtitle}\n${item.date}", style: const TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailPage(meeting: item))),
            ),
          );
        },
      ),
    );
  }
}