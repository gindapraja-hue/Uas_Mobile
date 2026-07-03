const mysql = require('mysql2/promise');

// ──────────────────────────────────────────────
//  GANTI sesuai konfigurasi MySQL Anda
// ──────────────────────────────────────────────
const dbConfig = {
  host: 'localhost',
  user: 'root',
  password: '',
  database: 'uas_ginda',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
};

const pool = mysql.createPool(dbConfig);

async function testConnection() {
  try {
    const conn = await pool.getConnection();
    console.log('✅ Database MySQL terhubung!');
    conn.release();
  } catch (err) {
    console.error('❌ Gagal koneksi ke database:', err.message);
    console.error('   Pastikan MySQL berjalan dan konfigurasi di db.js benar.');
  }
}

testConnection();

module.exports = pool;
