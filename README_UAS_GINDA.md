# 📚 Mobile Programming Hub — UAS (Lanjutan dari UTS)

Project ini melanjutkan project UTS (`uts_ginda`) dengan menambahkan fitur-fitur yang dibutuhkan untuk UAS, **tanpa mengubah** halaman Dashboard, List Materi, dan Profile yang sudah ada.

---

## ✅ Apa yang Ditambahkan untuk UAS

| Fitur | Keterangan |
|---|---|
| 🔐 **Login & Register** | Firebase Authentication — wajib login dulu sebelum masuk app. Jika akun belum ada, sistem otomatis arahkan ke halaman Daftar. |
| 📋 **CRUD Tugas & Materi** | Tab baru "Tugas" — tambah, lihat, edit, hapus data Tugas/Materi per pertemuan via REST API (Node.js + MySQL) |
| 📅 **Date Picker** | Pilih tanggal deadline/tanggal materi saat tambah/edit data |
| 🔘 **Status 3 Pilihan** | Radio button: Belum Dikerjakan / Sedang Dikerjakan / Selesai |
| 📌 **OptionMenu & ContextMenu** | PopupMenu di AppBar (Refresh, Pengaturan) + Long-press item untuk Edit/Hapus |
| 🌐 **Pengaturan Server** | Atur IP Address / host backend, dengan tombol Test Koneksi |
| 🧭 **Navigator** | Splash → Login/Register → MainShell (4 tab Bottom Nav) |

**Halaman UTS yang TIDAK diubah:** Dashboard, List Materi (data statis 6 pertemuan), Detail Page, Profile Page — semua tetap seperti aslinya, hanya ditambah tab baru di sebelahnya.

---

## 🗂️ Struktur Project

```
uas_ginda/                       # Project Flutter (lanjutan dari uts_ginda)
├── lib/
│   ├── main.dart                 # Entry point → SplashScreen
│   ├── main_shell.dart           # 🆕 Bottom Nav 4 tab + Logout menu
│   ├── firebase_options.dart     # 🆕 ⚠️ HARUS di-generate ulang (lihat Langkah 2)
│   ├── models/
│   │   ├── meeting_model.dart        (asli, tidak diubah)
│   │   └── task_materi_model.dart    🆕 model Tugas/Materi
│   ├── services/
│   │   ├── auth_service.dart         🆕 Firebase Auth
│   │   └── api_service.dart          🆕 REST API client
│   ├── pages/
│   │   ├── dashboard_page.dart       (asli, tidak diubah)
│   │   ├── list_page.dart            (asli, tidak diubah)
│   │   ├── detail_page.dart          (asli, tidak diubah)
│   │   ├── profile_page.dart         (asli, tidak diubah)
│   │   ├── splash_screen.dart        🆕 cek status login
│   │   ├── login_screen.dart         🆕
│   │   ├── register_screen.dart      🆕
│   │   ├── task_materi_page.dart     🆕 CRUD Tugas & Materi
│   │   └── settings_page.dart        🆕 atur IP server
│   └── widgets/
│       └── exercise_widgets.dart     (asli, tidak diubah)
├── assets/profile.jpeg           (asli, tidak diubah)
└── pubspec.yaml                  (ditambah: firebase_core, firebase_auth, http,
                                    shared_preferences, intl)

uas_ginda_backend/                # 🆕 Server Node.js
├── server.js
├── db.js
├── database.sql
└── package.json
```

---

## 🔥 LANGKAH 1 — Buat Project Firebase

1. Buka [Firebase Console](https://console.firebase.google.com)
2. **Add Project** → beri nama (misal: `uas-ginda`)
3. Masuk ke **Authentication** → tab **Sign-in method** → aktifkan **Email/Password**

---

## ⚙️ LANGKAH 2 — Generate `firebase_options.dart` (WAJIB)

```bash
# Sekali saja di komputer Anda:
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login

# Di dalam folder project uas_ginda:
cd uas_ginda
flutterfire configure
```

Saat `flutterfire configure` berjalan: pilih project Firebase Anda → **centang `web`** → Enter.
File `lib/firebase_options.dart` akan otomatis ter-overwrite dengan config yang benar.

---

## 🗄️ LANGKAH 3 — Setup Database MySQL

Buka phpMyAdmin / MySQL Workbench / Laragon, lalu jalankan file `uas_ginda_backend/database.sql`.

---

## 🚀 LANGKAH 4 — Jalankan Backend

Buka terminal (biarkan tetap terbuka):

```bash
cd uas_ginda_backend
npm install
npm start
```

Tunggu sampai muncul `✅ Database MySQL terhubung!`

---

## 📱 LANGKAH 5 — Jalankan Flutter di Chrome

Buka terminal **lain** (terpisah dari backend):

```bash
cd uas_ginda
flutter pub get
flutter run -d chrome
```

> 💡 Default host API sudah `localhost` — karena Chrome dan backend berjalan di komputer yang sama, tidak perlu ubah apapun di menu Pengaturan untuk testing.

---

## 🧪 Urutan Testing

1. App akan otomatis arahkan ke **Login** (karena belum ada akun tersimpan)
2. Klik **"Daftar di sini"** → isi email & password → **Daftar**
3. Kembali ke Login → masukkan email & password yang sama → **Masuk**
4. Masuk ke **MainShell** dengan 4 tab:
   - **Home**: Dashboard asli (form penilaian, progress, dll)
   - **List**: Daftar materi pertemuan asli (statis)
   - **Tugas**: 🆕 CRUD Tugas & Materi — coba tambah data baru, pilih tanggal, pilih status
     - Long-press salah satu item → ContextMenu (Edit/Hapus)
   - **Profile**: Halaman profil asli
5. Klik ikon **⋮** di pojok kanan atas (di atas semua tab) → coba **Pengaturan** atau **Logout**

---

## 📡 API Endpoints

| Method | Endpoint           | Deskripsi          |
|--------|---------------------|---------------------|
| GET    | `/api/tasks`        | Ambil semua data    |
| GET    | `/api/tasks/:id`    | Ambil data by ID    |
| POST   | `/api/tasks`        | Tambah data baru    |
| PUT    | `/api/tasks/:id`    | Update data         |
| DELETE | `/api/tasks/:id`    | Hapus data          |

Body contoh (POST/PUT):
```json
{
  "judul": "Tugas Akhir Flutter",
  "deskripsi": "Membuat aplikasi CRUD dengan REST API",
  "jenis": "Tugas",
  "tanggal": "2026-07-15",
  "status": "Sedang Dikerjakan"
}
```

---

## 🔮 Nanti — Pindah ke Emulator/HP Android

1. Jalankan ulang `flutterfire configure`, kali ini **centang juga `android`**, lalu download `google-services.json` dari Firebase Console dan taruh di `android/app/`
2. Di menu **Pengaturan** aplikasi, ganti `localhost` dengan **IP Address komputer Anda** (`ipconfig` / `ifconfig`)
3. Pastikan HP dan komputer di **WiFi yang sama**
4. `flutter run -d <device_android>`

---

## ❗ Troubleshooting

**Chrome blank putih:** `firebase_options.dart` masih placeholder → ulangi Langkah 2.

**Error pubspec / dependency conflict:** jalankan `flutter pub get` lagi setelah pastikan tidak ada koneksi terputus.

**"Connection refused" ke API:** pastikan terminal backend masih terbuka & `npm start` berjalan; cek host di Pengaturan = `localhost`.

**Firebase Auth error "configuration-not-found":** `flutterfire configure` belum dijalankan atau Email/Password belum diaktifkan di Firebase Console.

**MySQL connection error:** cek MySQL/Laragon/XAMPP berjalan; cek `uas_ginda_backend/db.js` (user/password sesuai instalasi Anda).
