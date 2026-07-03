import 'package:flutter/material.dart';

// --- PERTEMUAN 3: FORM INPUT DENGAN HASIL ---
class ExerciseP3 extends StatefulWidget {
  const ExerciseP3({super.key});
  @override
  State<ExerciseP3> createState() => _ExerciseP3State();
}

class _ExerciseP3State extends State<ExerciseP3> {
  final TextEditingController _nameController = TextEditingController();
  String _result = "";

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Masukkan Nama", border: OutlineInputBorder())),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () => setState(() => _result = _nameController.text),
          child: const Text("Submit"),
        ),
        if (_result.isNotEmpty) ...[
          const Divider(),
          Text("Hasil Input: $_result", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
        ]
      ],
    );
  }
}

// --- PERTEMUAN 6: CHECKBOX (BISA UNSELECT) ---
class ExerciseP6 extends StatefulWidget {
  const ExerciseP6({super.key});
  @override
  State<ExerciseP6> createState() => _ExerciseP6State();
}

class _ExerciseP6State extends State<ExerciseP6> {
  bool _isAgreed = false;
  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      title: const Text("Setuju Syarat & Ketentuan"),
      value: _isAgreed,
      onChanged: (val) => setState(() => _isAgreed = val!),
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}

// --- PERTEMUAN 7: HOBI (MULTI-SELECT & UNSELECT) ---
// --- PERTEMUAN 7: HOBI (MENGGUNAKAN RADIO) ---
class ExerciseP7 extends StatefulWidget {
  const ExerciseP7({super.key});
  @override
  State<ExerciseP7> createState() => _ExerciseP7State();
}

class _ExerciseP7State extends State<ExerciseP7> {
  // Ubah dari Map ke String tunggal agar berfungsi sebagai Radio Group
  String? _selectedHobby;

  // Daftar opsi hobi
  final List<String> _hobbyList = ["Coding", "Gaming", "Reading", "Music"];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Pilih Hobi Anda:", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        // Struktur .map tetap dipertahankan
        ..._hobbyList.map((String key) {
          return RadioListTile<String>(
            title: Text(key),
            value: key, // Nilai unik untuk opsi ini
            groupValue: _selectedHobby, // Variabel yang dipantau grup radio
            onChanged: (String? value) {
              setState(() => _selectedHobby = value);
            },
            controlAffinity: ListTileControlAffinity.trailing, // Ikon di kanan sesuai gambar
          );
        }).toList(),
        const Divider(),
        Text("Hobi Terpilih: ${_selectedHobby ?? ""}")
      ],
    );
  }
}