-- ============================================================
--  SETUP DATABASE - Jalankan file ini di MySQL / phpMyAdmin
-- ============================================================

CREATE DATABASE IF NOT EXISTS uas_ginda
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE uas_ginda;

CREATE TABLE IF NOT EXISTS tasks (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  judul      VARCHAR(255) NOT NULL,
  deskripsi  TEXT         NOT NULL,
  jenis      ENUM('Tugas', 'Materi') NOT NULL DEFAULT 'Tugas',
  tanggal    DATE         NOT NULL,
  status     ENUM('Belum Dikerjakan', 'Sedang Dikerjakan', 'Selesai')
             NOT NULL DEFAULT 'Belum Dikerjakan',
  created_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

INSERT INTO tasks (judul, deskripsi, jenis, tanggal, status) VALUES
  ('Tugas Form Input', 'Membuat form input nama dan menampilkan hasil submit', 'Tugas', '2026-04-10', 'Selesai'),
  ('Materi Pertemuan 5', 'Materi tentang ListView dan scrollable list di Flutter', 'Materi', '2026-04-22', 'Selesai'),
  ('Tugas CheckBox & Radio', 'Implementasi CheckBox dan Radio Button untuk form profil', 'Tugas', '2026-05-06', 'Sedang Dikerjakan'),
  ('Materi REST API', 'Mempelajari cara koneksi Flutter ke REST API menggunakan package http', 'Materi', '2026-06-15', 'Belum Dikerjakan'),
  ('Tugas UAS Akhir', 'Menyelesaikan aplikasi UAS dengan Firebase Auth dan REST API CRUD', 'Tugas', '2026-07-01', 'Belum Dikerjakan');

SELECT * FROM tasks;
