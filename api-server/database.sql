-- =====================================================
-- BMS Photo Database Schema
-- สร้างตารางสำหรับเก็บข้อมูลภาพถ่ายผู้ป่วย
-- =====================================================

-- ใช้ Database bms_photo (ต้องตรงกับ DB_NAME ใน .env)
-- หมายเหตุ: ถ้าใช้ HOSxP จริง ไม่ต้องรันสร้างตาราง patient/ovst/scan_type
--           ให้รันเฉพาะส่วน ALTER opdscan (เพิ่มคอลัมน์ staff) ด้านล่าง
USE bms_photo;

-- =====================================================
-- ตาราง patient - ข้อมูลผู้ป่วย
-- =====================================================
CREATE TABLE IF NOT EXISTS patient (
    hn VARCHAR(9) PRIMARY KEY COMMENT 'Hospital Number',
    pname VARCHAR(25) COMMENT 'คำนำหน้า',
    fname VARCHAR(100) COMMENT 'ชื่อ',
    lname VARCHAR(100) COMMENT 'นามสกุล',
    cid VARCHAR(13) COMMENT 'เลขบัตรประชาชน',
    birthday DATE COMMENT 'วันเกิด',
    sex VARCHAR(1) COMMENT 'เพศ (1=ชาย, 2=หญิง)',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_fname (fname),
    INDEX idx_lname (lname),
    INDEX idx_cid (cid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ข้อมูลผู้ป่วย';

-- =====================================================
-- ตาราง ovst - ข้อมูลการมารับบริการ (Visit)
-- =====================================================
CREATE TABLE IF NOT EXISTS ovst (
    vn VARCHAR(13) PRIMARY KEY COMMENT 'Visit Number',
    hn VARCHAR(9) NOT NULL COMMENT 'Hospital Number',
    vstdate DATE COMMENT 'วันที่มารับบริการ',
    vsttime TIME COMMENT 'เวลาที่มารับบริการ',
    spclty VARCHAR(10) COMMENT 'แผนกที่รับบริการ',
    doctor VARCHAR(100) COMMENT 'แพทย์ผู้ตรวจ',
    main_dep VARCHAR(100) COMMENT 'แผนกหลัก',
    main_dep_queue VARCHAR(20) COMMENT 'คิวแผนกหลัก',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_hn (hn),
    INDEX idx_vstdate (vstdate)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ข้อมูลการมารับบริการ';

-- =====================================================
-- ตาราง scan_type - ประเภทเอกสาร/ภาพสแกน
-- =====================================================
CREATE TABLE IF NOT EXISTS scan_type (
    scan_type_id INT AUTO_INCREMENT PRIMARY KEY,
    scan_type_code VARCHAR(10) COMMENT 'รหัสประเภท',
    scan_type_name VARCHAR(100) NOT NULL COMMENT 'ชื่อประเภท',
    active ENUM('Y', 'N') DEFAULT 'Y' COMMENT 'สถานะใช้งาน',
    sort_order INT DEFAULT 0 COMMENT 'ลำดับการแสดงผล',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_active (active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ประเภทเอกสาร/ภาพสแกน';

-- =====================================================
-- ตาราง opdscan - ข้อมูลภาพถ่าย/สแกน (ตรงกับโครงสร้างจริงใน dbtest3 / HOSxP)
-- เก็บภาพเป็น BLOB ในฐานข้อมูล (ไม่ใช่ path ไฟล์)
-- scan_id ไม่ใช่ AUTO_INCREMENT - server หา MAX(scan_id)+1 เอง (ตาม HOSxP)
-- =====================================================
CREATE TABLE IF NOT EXISTS opdscan (
    scan_id INT NOT NULL PRIMARY KEY COMMENT 'รหัสสแกน (HOSxP ไม่ใช้ auto-increment)',
    hn VARCHAR(9) COMMENT 'Hospital Number → patient.hn',
    scan_date_time DATETIME COMMENT 'วันเวลาที่บันทึก',
    pageno INT COMMENT 'เลขหน้า (ภาพเดี่ยว = 1)',
    scan_image LONGBLOB COMMENT 'ข้อมูลภาพ (BLOB)',
    image_type CHAR(3) COMMENT 'JPG / PNG / BMP',
    vn VARCHAR(13) COMMENT 'Visit Number → ovst.vn',
    scan_type_id INT COMMENT 'ประเภทเอกสาร → scan_type',
    officer_id INT COMMENT 'BMS Session id - รหัสเจ้าหน้าที่ผู้สแกน → officer.officer_id',
    check_right CHAR(1) COMMENT 'สถานะตรวจสิทธิ์ (Y/N)',
    send_datetime DATETIME COMMENT 'วันเวลาที่ส่งเข้า image server (sync)',
    INDEX idx_vn (vn),
    INDEX idx_hn (hn),
    INDEX idx_scan_type (scan_type_id),
    INDEX idx_scan_datetime (scan_date_time),
    INDEX idx_officer (officer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ข้อมูลภาพถ่าย/สแกน';

-- =====================================================
-- ข้อมูลเริ่มต้น - ประเภทเอกสาร
-- =====================================================
INSERT INTO scan_type (scan_type_code, scan_type_name, active, sort_order) VALUES
('ID', 'บัตรประชาชน', 'Y', 1),
('INS', 'บัตรประกันสังคม', 'Y', 2),
('REFER', 'ใบส่งตัว', 'Y', 3),
('LAB', 'ผลตรวจ Lab', 'Y', 4),
('XRAY', 'ผล X-Ray', 'Y', 5),
('CONSENT', 'ใบยินยอม', 'Y', 6),
('RX', 'ใบสั่งยา', 'Y', 7),
('CERT', 'ใบรับรองแพทย์', 'Y', 8),
('OTHER', 'อื่นๆ', 'Y', 99)
ON DUPLICATE KEY UPDATE scan_type_name = VALUES(scan_type_name);

-- =====================================================
-- ข้อมูลทดสอบ - ผู้ป่วยตัวอย่าง
-- =====================================================
INSERT INTO patient (hn, pname, fname, lname, cid, birthday, sex) VALUES
('000000001', 'นาย', 'ทดสอบ', 'ระบบ', '1234567890123', '1990-01-15', '1'),
('000000002', 'นาง', 'ทดสอบ', 'หญิง', '1234567890124', '1985-05-20', '2'),
('000000003', 'นางสาว', 'ตัวอย่าง', 'ข้อมูล', '1234567890125', '1995-12-01', '2')
ON DUPLICATE KEY UPDATE fname = VALUES(fname);

-- =====================================================
-- ข้อมูลทดสอบ - Visit ตัวอย่าง
-- =====================================================
INSERT INTO ovst (vn, hn, vstdate, vsttime, spclty, main_dep) VALUES
('680101000001', '000000001', CURDATE(), '09:00:00', 'MED', 'อายุรกรรม'),
('680101000002', '000000001', CURDATE(), '10:30:00', 'SURG', 'ศัลยกรรม'),
('680101000003', '000000002', CURDATE(), '11:00:00', 'OB', 'สูติ-นรีเวช'),
('680101000004', '000000003', CURDATE(), '14:00:00', 'DENT', 'ทันตกรรม')
ON DUPLICATE KEY UPDATE vstdate = VALUES(vstdate);
