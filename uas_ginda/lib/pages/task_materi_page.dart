import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cherry_toast/cherry_toast.dart';
import 'package:cherry_toast/resources/arrays.dart';
import '../models/task_materi_model.dart';
import '../services/api_service.dart';
import 'settings_page.dart';
import 'map_screen.dart';

class TaskMateriPage extends StatefulWidget {
  const TaskMateriPage({super.key});

  @override
  State<TaskMateriPage> createState() => _TaskMateriPageState();
}

class _TaskMateriPageState extends State<TaskMateriPage> {
  List<TaskMateri> _items = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _filter = 'Semua'; // Semua, Tugas, Materi

  static const Color _navy = Color(0xFF1A237E);

  @override
  void initState() {
    super.initState();
    _fetchItems();
  }

  Future<void> _fetchItems() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final items = await ApiService.getTasks();
      setState(() {
        _items = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  List<TaskMateri> get _filteredItems {
    if (_filter == 'Semua') return _items;
    return _items.where((e) => e.jenis == _filter).toList();
  }

  // P9 - Date Picker
  Future<void> _pickDate(
      TextEditingController controller, StateSetter setModalState) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      setModalState(() {
        controller.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Selesai':
        return const Color(0xFF2E7D32);
      case 'Sedang Dikerjakan':
        return const Color(0xFFEF6C00);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Selesai':
        return Icons.check_circle_rounded;
      case 'Sedang Dikerjakan':
        return Icons.autorenew_rounded;
      default:
        return Icons.schedule_rounded;
    }
  }

  void _showForm({TaskMateri? item}) {
    final isEdit = item != null;
    final judulCtrl = TextEditingController(text: item?.judul ?? '');
    final deskripsiCtrl = TextEditingController(text: item?.deskripsi ?? '');
    final tanggalCtrl = TextEditingController(text: item?.tanggal ?? '');
    String jenis = item?.jenis ?? 'Tugas';
    String status = item?.status ?? 'Belum Dikerjakan';
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEdit ? 'Edit Item' : 'Tambah Tugas / Materi',
                        style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: _navy),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Jenis: Tugas / Materi
                  Row(
                    children: [
                      Expanded(
                        child: _chipChoice(
                          label: 'Tugas',
                          icon: Icons.task_alt_rounded,
                          selected: jenis == 'Tugas',
                          onTap: () => setModalState(() => jenis = 'Tugas'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _chipChoice(
                          label: 'Materi',
                          icon: Icons.menu_book_rounded,
                          selected: jenis == 'Materi',
                          onTap: () => setModalState(() => jenis = 'Materi'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: judulCtrl,
                    decoration: InputDecoration(
                      labelText: 'Judul',
                      prefixIcon: const Icon(Icons.title_rounded),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Judul wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: deskripsiCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Deskripsi',
                      prefixIcon: const Icon(Icons.notes_rounded),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none),
                    ),
                    validator: (v) => v == null || v.isEmpty
                        ? 'Deskripsi wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: tanggalCtrl,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText:
                          jenis == 'Tugas' ? 'Deadline' : 'Tanggal Materi',
                      hintText: 'Pilih tanggal',
                      prefixIcon: const Icon(Icons.calendar_today_outlined),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none),
                    ),
                    onTap: () => _pickDate(tanggalCtrl, setModalState),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Tanggal wajib dipilih' : null,
                  ),
                  const SizedBox(height: 16),
                  const Text('Status',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  // P6/P7 style - Radio group untuk status (3 pilihan)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: TaskMateri.statusOptions.map((opt) {
                        return RadioListTile<String>(
                          dense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 12),
                          title: Text(opt, style: const TextStyle(fontSize: 13)),
                          value: opt,
                          groupValue: status,
                          activeColor: _statusColor(opt),
                          onChanged: (val) =>
                              setModalState(() => status = val!),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              setModalState(() => isSaving = true);
                              try {
                                final newItem = TaskMateri(
                                  judul: judulCtrl.text,
                                  deskripsi: deskripsiCtrl.text,
                                  jenis: jenis,
                                  tanggal: tanggalCtrl.text,
                                  status: status,
                                );
                                if (isEdit) {
                                  await ApiService.updateTask(
                                      item.id!, newItem);
                                } else {
                                  await ApiService.createTask(newItem);
                                }
                                if (!mounted) return;
                                Navigator.pop(ctx);
                                _fetchItems();
                                _showToast(
                                  isEdit
                                      ? 'Data berhasil diperbarui'
                                      : 'Data berhasil ditambahkan',
                                  success: true,
                                );
                              } catch (e) {
                                setModalState(() => isSaving = false);
                                _showToast(
                                    e.toString().replaceAll('Exception: ', ''),
                                    success: false);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _navy,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : Text(isEdit ? 'Simpan Perubahan' : 'Tambah Data'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chipChoice({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? _navy : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon,
                size: 20, color: selected ? Colors.white : Colors.grey.shade600),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : Colors.grey.shade700,
                )),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteItem(TaskMateri item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Data'),
        content: Text('Apakah Anda yakin ingin menghapus "${item.judul}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await ApiService.deleteTask(item.id!);
        _fetchItems();
        _showToast('Data berhasil dihapus', success: true);
      } catch (e) {
        _showToast(e.toString().replaceAll('Exception: ', ''), success: false);
      }
    }
  }

  // P12 - ContextMenu (long press)
  void _showContextMenu(TaskMateri item, Offset position) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
          position.dx, position.dy, position.dx + 1, position.dy + 1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      items: [
        const PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit_outlined, size: 18, color: Color(0xFF1A237E)),
              SizedBox(width: 10),
              Text('Edit'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, size: 18, color: Colors.red),
              SizedBox(width: 10),
              Text('Hapus'),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (value == 'edit') {
        _showForm(item: item);
      } else if (value == 'delete') {
        _deleteItem(item);
      }
    });
  }

  void _showToast(String message, {required bool success}) {
    if (!mounted) return;
    if (success) {
      CherryToast.success(
        title: const Text('Berhasil', style: TextStyle(fontWeight: FontWeight.bold)),
        description: Text(message),
        animationType: AnimationType.fromRight,
      ).show(context);
    } else {
      CherryToast.error(
        title: const Text('Gagal', style: TextStyle(fontWeight: FontWeight.bold)),
        description: Text(message),
        animationType: AnimationType.fromRight,
      ).show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text('Tugas & Materi',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // P12 - OptionMenu
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onSelected: (value) {
              if (value == 'settings') {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SettingsPage()));
              } else if (value == 'map') {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const MapScreen()));
              } else if (value == 'refresh') {
                _fetchItems();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'refresh',
                child: Row(children: [
                  Icon(Icons.refresh, size: 20, color: Colors.blue),
                  SizedBox(width: 10),
                  Text('Refresh Data'),
                ]),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(children: [
                  Icon(Icons.settings_outlined, size: 20, color: Colors.blue),
                  SizedBox(width: 10),
                  Text('Pengaturan Server'),
                ]),
              ),
              const PopupMenuItem(
                value: 'map',
                child: Row(children: [
                  Icon(Icons.map_outlined, size: 20, color: Colors.blue),
                  SizedBox(width: 10),
                  Text('Lokasi Kampus'),
                ]),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(),
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          // Filter Chips
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: ['Semua', 'Tugas', 'Materi'].map((f) {
                final isActive = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 9),
                      decoration: BoxDecoration(
                        color: isActive ? _navy : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isActive ? _navy : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        f,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isActive ? Colors.white : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? _buildErrorState()
                    : _filteredItems.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            onRefresh: _fetchItems,
                            child: ListView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 4, 16, 100),
                              itemCount: _filteredItems.length,
                              itemBuilder: (ctx, i) {
                                final item = _filteredItems[i];
                                return _buildItemCard(item);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 56, color: Colors.grey),
            const SizedBox(height: 16),
            Text(_errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 6),
            const Text(
              'Pastikan server backend sudah berjalan (npm start)',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _fetchItems,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: _navy, foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 56, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text('Belum ada data', style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Text('Tekan tombol + untuk menambah',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildItemCard(TaskMateri item) {
    final isTugas = item.jenis == 'Tugas';
    final typeColor = isTugas ? const Color(0xFFEF6C00) : _navy;
    final stColor = _statusColor(item.status);

    return GestureDetector(
      onLongPressStart: (details) =>
          _showContextMenu(item, details.globalPosition),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: typeColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isTugas ? Icons.task_alt_rounded : Icons.menu_book_rounded,
              color: typeColor,
            ),
          ),
          title: Text(item.judul,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                item.deskripsi,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 6),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: typeColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(item.jenis,
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: typeColor)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: stColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_statusIcon(item.status), size: 11, color: stColor),
                        const SizedBox(width: 3),
                        Text(item.status,
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: stColor)),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 11, color: Colors.grey.shade500),
                      const SizedBox(width: 3),
                      Text(item.tanggal,
                          style:
                              TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                    ],
                  ),
                ],
              ),
            ],
          ),
          trailing: IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.grey, size: 20),
            onPressed: () {
              _showContextMenu(item, const Offset(300, 300));
            },
          ),
        ),
      ),
    );
  }
}