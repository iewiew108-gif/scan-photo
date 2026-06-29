# BMS Photo API Server (Gateway)

API Server สำหรับเชื่อมต่อแอป BMS Photo กับ MySQL Database

## 📋 ความต้องการ

- Node.js 18+
- MySQL 5.7+ หรือ MariaDB 10+
- Windows / Linux / macOS

## 🚀 วิธีติดตั้งและเปิดใช้งาน

### ขั้นตอนที่ 1: ติดตั้ง Dependencies

```bash
cd api-server
npm install
```

### ขั้นตอนที่ 2: สร้าง Database

1. เปิด MySQL Client (phpMyAdmin, MySQL Workbench, หรือ command line)
2. รัน SQL script ใน `database.sql`

```bash
mysql -u root -p < database.sql
```

หรือ copy เนื้อหาใน `database.sql` ไป run ใน phpMyAdmin

### ขั้นตอนที่ 3: ตั้งค่า Environment

1. Copy ไฟล์ `.env.example` เป็น `.env`
2. แก้ไขค่าตามการตั้งค่า MySQL ของคุณ

```bash
copy .env.example .env
```

แก้ไขไฟล์ `.env`:
```env
# Server Configuration
PORT=3000
HOST=0.0.0.0

# MySQL Database Configuration
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=รหัสผ่าน_MySQL_ของคุณ
DB_NAME=bms_photo
```

### ขั้นตอนที่ 4: เปิด Server

```bash
npm start
```

หรือใช้ nodemon (สำหรับ development):
```bash
npm run dev
```

## ✅ ทดสอบการทำงาน

เปิด Browser แล้วเข้า:
```
http://localhost:3000/api/health
```

ถ้าเห็น `{"status":"ok","message":"BMS Photo API Server is running"}` แสดงว่าทำงานปกติ

## 📱 ตั้งค่าในแอป

1. เปิดแอป BMS Photo
2. กดปุ่ม ⚙️ (Settings) ที่มุมขวาบน
3. กรอกค่า:
   - **Server IP**: IP ของเครื่องที่รัน API Server (ดูจาก `ipconfig`)
   - **Port**: 3000 (หรือตามที่ตั้งค่าใน .env)
   - **API Path**: /api
4. กด "ทดสอบการเชื่อมต่อ"
5. กด "บันทึกการตั้งค่า"

## 🔍 หา IP Address ของเครื่อง

### Windows:
```bash
ipconfig
```
ดูที่ "IPv4 Address" เช่น `192.168.1.100`

### Linux/macOS:
```bash
ifconfig
# หรือ
ip addr
```

## 📡 API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/health | ตรวจสอบสถานะ Server |
| GET | /api/patients/search?q= | ค้นหาผู้ป่วย |
| GET | /api/patients/:hn | ดูข้อมูลผู้ป่วยตาม HN |
| GET | /api/ovst?hn= | ดูรายการ Visit |
| GET | /api/scan_type | ดูประเภทเอกสาร |
| GET | /api/opdscan?hn=&vn= | ดูรูปภาพที่ถ่าย |
| POST | /api/opdscan/upload | อัพโหลดรูปภาพ |
| DELETE | /api/opdscan/:id | ลบรูปภาพ |

## ⚠️ หมายเหตุสำคัญ

1. **Firewall**: ต้องเปิด Port 3000 ใน Windows Firewall
2. **WiFi เดียวกัน**: มือถือและ Server ต้องอยู่ใน WiFi วงเดียวกัน
3. **HOSxP**: ถ้าใช้ HOSxP อยู่แล้ว ไม่ต้องสร้างตาราง patient และ ovst

## 🔧 แก้ไขปัญหา

### ไม่สามารถเชื่อมต่อได้
1. ตรวจสอบว่า Server รันอยู่
2. ตรวจสอบ IP Address ถูกต้อง
3. ตรวจสอบว่าอยู่ WiFi วงเดียวกัน
4. ตรวจสอบ Firewall

### Error: ECONNREFUSED
- MySQL ไม่ได้รันอยู่ หรือ ตั้งค่า DB ผิด

### Error: ER_ACCESS_DENIED_ERROR
- Username หรือ Password MySQL ผิด
