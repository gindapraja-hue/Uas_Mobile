import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_materi_model.dart';

class ApiService {
  // Default localhost karena dijalankan di Chrome (web) pada komputer yang sama dengan server.
  // Saat pindah ke HP/emulator, ganti lewat menu Pengaturan dengan IP komputer (jaringan WiFi yang sama).
  static const String _defaultIp = 'localhost';
  static const int _port = 3000;

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final ip = prefs.getString('server_ip') ?? _defaultIp;
    return 'http://$ip:$_port/api';
  }

  static Future<void> saveServerIp(String ip) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_ip', ip);
  }

  static Future<String> getSavedIp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('server_ip') ?? _defaultIp;
  }

  // ─── GET ALL ──────────────────────────────────────────
  static Future<List<TaskMateri>> getTasks() async {
    final baseUrl = await getBaseUrl();
    final response = await http
        .get(Uri.parse('$baseUrl/tasks'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => TaskMateri.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat data (${response.statusCode})');
    }
  }

  // ─── CREATE ───────────────────────────────────────────
  static Future<TaskMateri> createTask(TaskMateri item) async {
    final baseUrl = await getBaseUrl();
    final response = await http
        .post(
          Uri.parse('$baseUrl/tasks'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(item.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 201) {
      return TaskMateri.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Gagal menambah data: ${response.body}');
    }
  }

  // ─── UPDATE ───────────────────────────────────────────
  static Future<TaskMateri> updateTask(int id, TaskMateri item) async {
    final baseUrl = await getBaseUrl();
    final response = await http
        .put(
          Uri.parse('$baseUrl/tasks/$id'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(item.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      return TaskMateri.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Gagal mengupdate data: ${response.body}');
    }
  }

  // ─── DELETE ───────────────────────────────────────────
  static Future<void> deleteTask(int id) async {
    final baseUrl = await getBaseUrl();
    final response = await http
        .delete(Uri.parse('$baseUrl/tasks/$id'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus data: ${response.body}');
    }
  }
}
