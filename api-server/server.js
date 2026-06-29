const express = require('express');
const mysql = require('mysql2/promise');
const multer = require('multer');
const cors = require('cors');
const path = require('path');
const fs = require('fs');
const { v4: uuidv4 } = require('uuid');
require('dotenv').config();

const app = express();

// Configuration
const PORT = process.env.PORT || 3000;
const HOST = process.env.HOST || '0.0.0.0';
const UPLOAD_DIR = process.env.UPLOAD_DIR || './uploads';

// Create uploads directory if not exists
if (!fs.existsSync(UPLOAD_DIR)) {
  fs.mkdirSync(UPLOAD_DIR, { recursive: true });
}

// Middleware
app.use(cors());
app.use(express.json());
app.use('/uploads', express.static(UPLOAD_DIR));

// MySQL Connection Pool
const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 3306,
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'bms_photo',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

// Multer Configuration for memory storage (BLOB)
const memoryStorage = multer.memoryStorage();

const upload = multer({
  storage: memoryStorage,
  limits: { fileSize: parseInt(process.env.MAX_FILE_SIZE) || 10485760 },
  fileFilter: (req, file, cb) => {
    const allowedTypes = /jpeg|jpg|png|gif/;
    const extname = allowedTypes.test(path.extname(file.originalname).toLowerCase());
    const mimetype = allowedTypes.test(file.mimetype);
    if (extname && mimetype) {
      return cb(null, true);
    }
    cb(new Error('Only image files are allowed'));
  }
});

// ============ API ENDPOINTS ============

// Health Check
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', message: 'BMS Photo API Server is running' });
});

// ============ PATIENTS ============

// Search Patients from patient table
app.get('/api/patients/search', async (req, res) => {
  try {
    const { q } = req.query;

    let query;
    let params;

    if (q && q.trim() !== '') {
      // ค้นหาคนไข้ตาม keyword
      query = `
        SELECT
          p.hn,
          p.pname,
          p.fname,
          p.lname,
          p.birthday,
          p.sex,
          p.cid
        FROM patient p
        WHERE p.hn LIKE ? OR p.fname LIKE ? OR p.lname LIKE ? OR p.cid LIKE ?
        ORDER BY p.hn DESC
        LIMIT 100
      `;
      params = [`%${q}%`, `%${q}%`, `%${q}%`, `%${q}%`];
    } else {
      // แสดงรายการคนไข้ล่าสุด
      query = `
        SELECT
          p.hn,
          p.pname,
          p.fname,
          p.lname,
          p.birthday,
          p.sex,
          p.cid
        FROM patient p
        ORDER BY p.hn DESC
        LIMIT 100
      `;
      params = [];
    }

    const [rows] = await pool.execute(query, params);

    const patients = rows.map(row => ({
      hn: row.hn,
      pname: row.pname || '',
      fname: row.fname || '',
      lname: row.lname || '',
      firstName: row.fname || '',
      lastName: row.lname || '',
      fullName: `${row.pname || ''}${row.fname || ''} ${row.lname || ''}`.trim(),
      birthday: row.birthday,
      sex: row.sex,
      cid: row.cid
    }));

    res.json(patients);
  } catch (error) {
    console.error('Search patients error:', error);
    res.status(500).json({ error: error.message });
  }
});

// Get Patient by HN
app.get('/api/patients/:hn', async (req, res) => {
  try {
    const { hn } = req.params;
    const [rows] = await pool.execute(
      `SELECT hn, pname, fname, lname, birthday, sex, cid
       FROM patient WHERE hn = ?`,
      [hn]
    );

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Patient not found' });
    }

    const row = rows[0];
    res.json({
      hn: row.hn,
      pname: row.pname || '',
      fname: row.fname || '',
      lname: row.lname || '',
      firstName: row.fname || '',
      lastName: row.lname || '',
      fullName: `${row.pname || ''}${row.fname || ''} ${row.lname || ''}`.trim(),
      birthday: row.birthday,
      sex: row.sex,
      cid: row.cid
    });
  } catch (error) {
    console.error('Get patient error:', error);
    res.status(500).json({ error: error.message });
  }
});

// ============ VISITS (OVST) ============

// Check Visit Protection - ตรวจสอบสิทธิ์การเข้าถึง visit
app.get('/api/visit/check-protection', async (req, res) => {
  try {
    const { hn, staff } = req.query;
    if (!hn) {
      return res.status(400).json({ error: 'HN parameter is required' });
    }

    const staffName = staff || 'aew';

    // Query to get protected VNs
    const [rows] = await pool.execute(
      `SELECT v.vn
       FROM visit_protect v, ovst o
       WHERE o.vn = v.vn AND o.hn = ?
       AND (
         (v.visit_protect_type_id = 3)
         OR (v.visit_protect_type_id = 1 AND v.protect_staff <> ?)
         OR (v.visit_protect_type_id = 2 AND 1=0)
       )`,
      [hn, staffName]
    );

    const protectedVns = rows.map(row => row.vn);
    res.json({ protectedVns });
  } catch (error) {
    console.error('Check visit protection error:', error);
    res.status(500).json({ error: error.message });
  }
});

// Get Patient Visits with Details
app.get('/api/ovst', async (req, res) => {
  try {
    const { hn, staff } = req.query;
    if (!hn) {
      return res.status(400).json({ error: 'HN parameter is required' });
    }

    const staffName = staff || 'aew';

    // First get protected VNs
    const [protectedRows] = await pool.execute(
      `SELECT v.vn
       FROM visit_protect v, ovst o
       WHERE o.vn = v.vn AND o.hn = ?
       AND (
         (v.visit_protect_type_id = 3)
         OR (v.visit_protect_type_id = 1 AND v.protect_staff <> ?)
         OR (v.visit_protect_type_id = 2 AND 1=0)
       )`,
      [hn, staffName]
    );
    const protectedVns = protectedRows.map(row => row.vn);

    // Get visits with details
    const [rows] = await pool.execute(
      `SELECT
        o.vn,
        o.vstdate,
        o.vsttime,
        v.age_y,
        s.name as spclty_name,
        o.staff,
        d.name as doctor_name,
        i.name as diagnosis_name,
        v.income,
        k.department as current_dep_name
       FROM ovst o
       LEFT OUTER JOIN spclty s ON s.spclty = o.spclty
       LEFT OUTER JOIN vn_stat v ON v.vn = o.vn
       LEFT OUTER JOIN doctor d ON d.code = v.dx_doctor
       LEFT OUTER JOIN kskdepartment k ON k.depcode = o.cur_dep
       LEFT OUTER JOIN icd101 i ON i.code = v.main_pdx
       WHERE o.hn = ?
       AND (o.anonymous_visit IS NULL OR o.anonymous_visit = 'N')
       ORDER BY o.vstdate DESC, o.vsttime DESC
       LIMIT 100`,
      [hn]
    );

    const visits = rows.map(row => ({
      vn: row.vn,
      hn: hn,
      vstdate: row.vstdate,
      vsttime: row.vsttime,
      visitDate: row.vstdate,
      visitTime: row.vsttime,
      ageY: row.age_y,
      spcltyName: row.spclty_name,
      staff: row.staff,
      doctorName: row.doctor_name,
      diagnosisName: row.diagnosis_name,
      income: row.income,
      currentDepName: row.current_dep_name,
      isProtected: protectedVns.includes(row.vn)
    }));

    res.json(visits);
  } catch (error) {
    console.error('Get visits error:', error);
    res.status(500).json({ error: error.message });
  }
});

// ============ OFFICER (BMS Session) ============

// Get Officer by id - ดึงข้อมูลเจ้าหน้าที่จาก BMS Session id (officer_id)
app.get('/api/officer/:id', async (req, res) => {
  try {
    const { id } = req.params;

    // ใช้ SELECT * เพื่อรองรับ schema ที่คอลัมน์ต่างกัน (บางรุ่นไม่มี officer_login_name)
    const [rows] = await pool.execute(
      'SELECT * FROM officer WHERE officer_id = ?',
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Officer not found' });
    }

    const row = rows[0];
    // ชื่อหลัก = officer_name; ถ้าว่างประกอบจาก pname+fname+lname
    const composedName = `${row.officer_pname || ''}${row.officer_fname || ''} ${row.officer_lname || ''}`.trim();
    res.json({
      officerId: row.officer_id,
      officerName: row.officer_name || composedName,
      loginName: row.officer_login_name || null,
      active: row.officer_active || null
    });
  } catch (error) {
    console.error('Get officer error:', error);
    res.status(500).json({ error: error.message });
  }
});

// ============ SCAN TYPES ============

// Get Scan Types
app.get('/api/scan_type', async (req, res) => {
  try {
    const [rows] = await pool.execute(
      `SELECT scan_type_id as id, scan_type_name as name
       FROM scan_type
       ORDER BY scan_type_name ASC`
    );

    res.json(rows);
  } catch (error) {
    console.error('Get scan types error:', error);
    res.status(500).json({ error: error.message });
  }
});

// ============ OPD SCAN (Images) - ตาราง opdscan ============

// Get Patient Scanned Images
app.get('/api/opdscan', async (req, res) => {
  try {
    const { hn, vn } = req.query;
    if (!hn) {
      return res.status(400).json({ error: 'HN parameter is required' });
    }

    let query = `SELECT os.scan_id, os.hn, os.scan_date_time, os.image_type, os.vn,
                        os.scan_type_id, os.officer_id, os.check_right,
                        st.scan_type_name
                 FROM opdscan os
                 LEFT JOIN scan_type st ON os.scan_type_id = st.scan_type_id
                 WHERE os.hn = ?`;
    const params = [hn];

    if (vn) {
      query += ' AND os.vn = ?';
      params.push(vn);
    }

    query += ' ORDER BY os.scan_date_time DESC';

    const [rows] = await pool.execute(query, params);

    const scans = rows.map(row => ({
      id: row.scan_id,
      vn: row.vn,
      hn: row.hn,
      scanTypeId: row.scan_type_id,
      scanTypeName: row.scan_type_name,
      imageType: row.image_type,
      officerId: row.officer_id,
      checkRight: row.check_right,
      scanDatetime: row.scan_date_time
    }));

    res.json(scans);
  } catch (error) {
    console.error('Get scans error:', error);
    res.status(500).json({ error: error.message });
  }
});

// Get Single Image as Base64 or Binary
app.get('/api/opdscan/:id/image', async (req, res) => {
  try {
    const { id } = req.params;
    const { format } = req.query; // 'base64' or 'binary'

    const [rows] = await pool.execute(
      'SELECT scan_image, image_type FROM opdscan WHERE scan_id = ?',
      [id]
    );

    if (rows.length === 0 || !rows[0].scan_image) {
      return res.status(404).json({ error: 'Image not found' });
    }

    const imageBuffer = rows[0].scan_image;
    const imageType = rows[0].image_type || 'JPG';

    if (format === 'base64') {
      const base64 = imageBuffer.toString('base64');
      res.json({
        image: base64,
        imageType: imageType,
        mimeType: `image/${imageType.toLowerCase()}`
      });
    } else {
      // Return binary
      const mimeType = imageType.toLowerCase() === 'png' ? 'image/png' : 'image/jpeg';
      res.set('Content-Type', mimeType);
      res.send(imageBuffer);
    }
  } catch (error) {
    console.error('Get image error:', error);
    res.status(500).json({ error: error.message });
  }
});

// Upload Image to opdscan table (BLOB)
app.post('/api/opdscan/upload', upload.single('image'), async (req, res) => {
  try {
    const { vn, hn, scan_type_id, officer_id } = req.body;

    if (!vn || !hn || !scan_type_id) {
      return res.status(400).json({ error: 'vn, hn, and scan_type_id are required' });
    }

    if (!req.file) {
      return res.status(400).json({ error: 'Image file is required' });
    }

    // Get image type from extension
    const ext = path.extname(req.file.originalname).toLowerCase().replace('.', '').toUpperCase();
    const imageType = ext === 'JPEG' ? 'JPG' : ext;

    // Get next scan_id
    const [maxIdResult] = await pool.execute('SELECT MAX(scan_id) as maxId FROM opdscan');
    const nextScanId = (maxIdResult[0].maxId || 0) + 1;

    // Insert with BLOB
    // pageno = 1 (ภาพเดี่ยว), check_right = 'N', officer_id = BMS Session id ผู้สแกน
    const [result] = await pool.execute(
      `INSERT INTO opdscan (scan_id, hn, scan_date_time, pageno, scan_image, image_type, vn, scan_type_id, officer_id, check_right)
       VALUES (?, ?, NOW(), 1, ?, ?, ?, ?, ?, 'N')`,
      [nextScanId, hn, req.file.buffer, imageType, vn, scan_type_id, officer_id || null]
    );

    // Get the inserted record
    const [rows] = await pool.execute(
      `SELECT os.scan_id, os.hn, os.scan_date_time, os.image_type, os.vn,
              os.scan_type_id, os.officer_id, os.check_right,
              st.scan_type_name
       FROM opdscan os
       LEFT JOIN scan_type st ON os.scan_type_id = st.scan_type_id
       WHERE os.scan_id = ?`,
      [nextScanId]
    );

    const row = rows[0];
    res.status(201).json({
      id: row.scan_id,
      vn: row.vn,
      hn: row.hn,
      scanTypeId: row.scan_type_id,
      scanTypeName: row.scan_type_name,
      imageType: row.image_type,
      officerId: row.officer_id,
      checkRight: row.check_right,
      scanDatetime: row.scan_date_time
    });
  } catch (error) {
    console.error('Upload image error:', error);
    res.status(500).json({ error: error.message });
  }
});

// Delete Scan
app.delete('/api/opdscan/:id', async (req, res) => {
  try {
    const { id } = req.params;

    // Check if exists
    const [rows] = await pool.execute(
      'SELECT scan_id FROM opdscan WHERE scan_id = ?',
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Scan not found' });
    }

    // Delete from database
    await pool.execute('DELETE FROM opdscan WHERE scan_id = ?', [id]);

    res.status(204).send();
  } catch (error) {
    console.error('Delete scan error:', error);
    res.status(500).json({ error: error.message });
  }
});

// ============ START SERVER ============

app.listen(PORT, HOST, () => {
  console.log('='.repeat(50));
  console.log('  BMS Photo API Server');
  console.log('='.repeat(50));
  console.log(`  Status: Running`);
  console.log(`  Host: ${HOST}`);
  console.log(`  Port: ${PORT}`);
  console.log(`  URL: http://${HOST}:${PORT}`);
  console.log('='.repeat(50));
  console.log('  Endpoints:');
  console.log('  - GET  /api/health');
  console.log('  - GET  /api/patients/search?q=');
  console.log('  - GET  /api/patients/:hn');
  console.log('  - GET  /api/visit/check-protection?hn=&staff=');
  console.log('  - GET  /api/ovst?hn=&staff=');
  console.log('  - GET  /api/scan_type');
  console.log('  - GET  /api/opdscan?hn=&vn=');
  console.log('  - GET  /api/opdscan/:id/image?format=base64');
  console.log('  - POST /api/opdscan/upload');
  console.log('  - DELETE /api/opdscan/:id');
  console.log('='.repeat(50));
});
