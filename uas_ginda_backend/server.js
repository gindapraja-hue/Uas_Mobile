const express = require('express');
const cors = require('cors');
const db = require('./db');

const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.use((req, res, next) => {
  const now = new Date().toLocaleTimeString('id-ID');
  console.log(`[${now}] ${req.method} ${req.url}`);
  next();
});

app.get('/', (req, res) => {
  res.json({
    message: '📚 UAS Ginda - Tugas & Materi API berjalan!',
    version: '1.0.0',
    endpoints: {
      'GET    /api/tasks':     'Ambil semua tugas & materi',
      'GET    /api/tasks/:id': 'Ambil data by ID',
      'POST   /api/tasks':     'Tambah data baru',
      'PUT    /api/tasks/:id': 'Update data',
      'DELETE /api/tasks/:id': 'Hapus data',
    },
  });
});

const STATUS_VALUES = ['Belum Dikerjakan', 'Sedang Dikerjakan', 'Selesai'];

// ─── GET ALL ──────────────────────────────────────────
app.get('/api/tasks', async (req, res) => {
  try {
    const [rows] = await db.query('SELECT * FROM tasks ORDER BY id DESC');
    res.json(rows);
  } catch (err) {
    console.error('GET /api/tasks error:', err);
    res.status(500).json({ error: 'Gagal mengambil data.' });
  }
});

// ─── GET BY ID ────────────────────────────────────────
app.get('/api/tasks/:id', async (req, res) => {
  try {
    const [rows] = await db.query('SELECT * FROM tasks WHERE id = ?', [req.params.id]);
    if (rows.length === 0) {
      return res.status(404).json({ error: 'Data tidak ditemukan.' });
    }
    res.json(rows[0]);
  } catch (err) {
    console.error('GET /api/tasks/:id error:', err);
    res.status(500).json({ error: 'Gagal mengambil data.' });
  }
});

// ─── CREATE ───────────────────────────────────────────
app.post('/api/tasks', async (req, res) => {
  const { judul, deskripsi, jenis, tanggal, status } = req.body;

  if (!judul || !deskripsi || !jenis || !tanggal) {
    return res.status(400).json({
      error: 'Field judul, deskripsi, jenis, dan tanggal wajib diisi.',
    });
  }
  if (!['Tugas', 'Materi'].includes(jenis)) {
    return res.status(400).json({ error: 'Jenis harus "Tugas" atau "Materi".' });
  }
  const finalStatus = STATUS_VALUES.includes(status) ? status : 'Belum Dikerjakan';

  try {
    const [result] = await db.query(
      'INSERT INTO tasks (judul, deskripsi, jenis, tanggal, status) VALUES (?, ?, ?, ?, ?)',
      [judul.trim(), deskripsi.trim(), jenis, tanggal, finalStatus]
    );
    const [newItem] = await db.query('SELECT * FROM tasks WHERE id = ?', [result.insertId]);
    res.status(201).json(newItem[0]);
  } catch (err) {
    console.error('POST /api/tasks error:', err);
    res.status(500).json({ error: 'Gagal menambah data.' });
  }
});

// ─── UPDATE ───────────────────────────────────────────
app.put('/api/tasks/:id', async (req, res) => {
  const { judul, deskripsi, jenis, tanggal, status } = req.body;

  if (!judul || !deskripsi || !jenis || !tanggal) {
    return res.status(400).json({
      error: 'Field judul, deskripsi, jenis, dan tanggal wajib diisi.',
    });
  }
  const finalStatus = STATUS_VALUES.includes(status) ? status : 'Belum Dikerjakan';

  try {
    const [result] = await db.query(
      'UPDATE tasks SET judul = ?, deskripsi = ?, jenis = ?, tanggal = ?, status = ? WHERE id = ?',
      [judul.trim(), deskripsi.trim(), jenis, tanggal, finalStatus, req.params.id]
    );
    if (result.affectedRows === 0) {
      return res.status(404).json({ error: 'Data tidak ditemukan.' });
    }
    const [updated] = await db.query('SELECT * FROM tasks WHERE id = ?', [req.params.id]);
    res.json(updated[0]);
  } catch (err) {
    console.error('PUT /api/tasks/:id error:', err);
    res.status(500).json({ error: 'Gagal mengupdate data.' });
  }
});

// ─── DELETE ───────────────────────────────────────────
app.delete('/api/tasks/:id', async (req, res) => {
  try {
    const [result] = await db.query('DELETE FROM tasks WHERE id = ?', [req.params.id]);
    if (result.affectedRows === 0) {
      return res.status(404).json({ error: 'Data tidak ditemukan.' });
    }
    res.json({ message: 'Data berhasil dihapus.', id: req.params.id });
  } catch (err) {
    console.error('DELETE /api/tasks/:id error:', err);
    res.status(500).json({ error: 'Gagal menghapus data.' });
  }
});

app.use((req, res) => {
  res.status(404).json({ error: 'Endpoint tidak ditemukan.' });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log('');
  console.log('🚀 ─────────────────────────────────────────');
  console.log(`   UAS Ginda API berjalan di port ${PORT}`);
  console.log(`   Lokal   : http://localhost:${PORT}`);
  console.log('   Jaringan: http://<IP_ANDA>:' + PORT);
  console.log('   CORS diaktifkan untuk Flutter Web (Chrome)');
  console.log('─────────────────────────────────────────────');
  console.log('');
});
