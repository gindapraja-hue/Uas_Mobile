class TaskMateri {
  final int? id;
  final String judul;
  final String deskripsi;
  final String jenis; // "Tugas" atau "Materi"
  final String tanggal; // deadline / tanggal materi (yyyy-MM-dd)
  final String status; // "Belum Dikerjakan" | "Sedang Dikerjakan" | "Selesai"

  static const List<String> statusOptions = [
    'Belum Dikerjakan',
    'Sedang Dikerjakan',
    'Selesai',
  ];

  TaskMateri({
    this.id,
    required this.judul,
    required this.deskripsi,
    required this.jenis,
    required this.tanggal,
    this.status = 'Belum Dikerjakan',
  });

  factory TaskMateri.fromJson(Map<String, dynamic> json) {
    return TaskMateri(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()),
      judul: json['judul'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      jenis: json['jenis'] ?? 'Tugas',
      tanggal: json['tanggal']?.toString() ?? '',
      status: statusOptions.contains(json['status'])
          ? json['status']
          : 'Belum Dikerjakan',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'deskripsi': deskripsi,
      'jenis': jenis,
      'tanggal': tanggal,
      'status': status,
    };
  }
}
