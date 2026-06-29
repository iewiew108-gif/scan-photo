# 📦 HANDOVER — BMS Photo

เอกสารส่งต่องาน สำหรับนำโปรเจกต์ไปพัฒนาต่อที่เครื่อง/ทีมอื่น
อัปเดตล่าสุด: 2026-06-29

---

## 1. ภาพรวมโปรเจกต์

แอป **Flutter** สำหรับถ่าย/อัปโหลดรูปเอกสารผู้ป่วย ผูกกับ Visit แล้วบันทึกลงฐานข้อมูล HOSxP
ผ่าน **API Server (Node.js + MySQL)** ที่ทำหน้าที่เป็น gateway

```
[Flutter App]  ──HTTP/REST──>  [Node.js API Server]  ──mysql2──>  [MySQL / HOSxP : dbtest3]
 (มือถือ/แท็บเล็ต)               (api-server/, port 3000)
```

**ฟังก์ชันหลัก:** ค้นหาผู้ป่วย → เลือก Visit → เลือกประเภทเอกสาร → ถ่าย/อัปโหลดรูป → ดูรูปย้อนหลัง

---

## 2. โครงสร้างโฟลเดอร์

```
.
├── lib/                          # Flutter app
│   ├── main.dart                 # entry — โหลด settings, set ApiConstants, home = HomeScreen
│   ├── core/
│   │   ├── constants/api_constants.dart   # baseUrl + staff + officerId + endpoints
│   │   ├── models/               # patient, visit, scan_type, opd_scan, officer
│   │   └── services/
│   │       ├── api_service.dart       # เรียก API จริง (ที่ใช้งานจริง)
│   │       └── mock_api_service.dart  # mock data (ทดสอบไม่ต้องมี backend)
│   └── features/
│       ├── home/                 # ★ adaptive shell (มือถือ vs แท็บเล็ต master-detail)
│       ├── patient_search/
│       ├── visit_selection/
│       ├── camera_upload/
│       ├── document_type/
│       ├── image_preview/
│       └── settings/             # ตั้งค่า server + BMS Session (officer)
└── api-server/                   # ★ Backend (ดู §4)
    ├── server.js                 # Express + endpoints ทั้งหมด
    ├── database.sql              # schema (mock + คอมเมนต์ HOSxP จริง)
    ├── .env.example              # ตัวอย่าง config
    └── .env                      # ★ config จริง (ไม่อยู่ใน git — ดู §6)
```

---

## 3. วิธี Setup ที่ปลายทาง

### 3.1 Flutter app
```bash
flutter pub get
flutter run                 # มือถือ/emulator ที่ต่ออยู่
# หรือ
flutter run -d chrome       # บนเบราว์เซอร์ (ดู UI เร็วสุด)
flutter build apk --release # สร้าง APK
```
ข้อกำหนด: Flutter SDK 3.16+, Dart 3.2+

### 3.2 API Server
```bash
cd api-server
npm install                 # ติดตั้ง dependencies (node_modules ไม่ได้ก็อปมา)
cp .env.example .env        # แล้วแก้ค่า DB ใน .env
npm start                   # หรือ npm run dev (nodemon)
# ทดสอบ: http://localhost:3000/api/health
```
ข้อกำหนด: Node.js 18+, MySQL 5.7+/MariaDB 10+

### 3.3 ตั้งค่าในแอป (หน้า ⚙️ Settings)
- **Server IP / Port / API Path** — ชี้ไป API server (มือถือกับ server ต้องอยู่ WiFi วงเดียวกัน, เปิด firewall port 3000)
- **ชื่อผู้ใช้ (BMS Login)** — loginname ใช้ตรวจสิทธิ์ visit (`visit_protect`)
- **Officer ID (BMS Session)** — รหัสเจ้าหน้าที่ → กด 🔍 ดึงชื่อมาแสดง + auto-fill BMS Login

---

## 4. ฐานข้อมูล (ตารางที่ใช้จริงใน dbtest3 / HOSxP)

> ⚠️ ใช้ HOSxP จริง: ไม่ต้องสร้าง `patient`, `ovst`, `officer`, `scan_type` (มีอยู่แล้ว) — ใช้แค่ `opdscan`

### `opdscan` — รูปสแกน (ตารางหลัก, เก็บภาพเป็น BLOB)
| คอลัมน์ | ชนิด | หมายเหตุ |
|---------|------|----------|
| `scan_id` | int PK | **ไม่ auto-increment** — server หา `MAX(scan_id)+1` |
| `hn` | varchar(9) | → patient.hn |
| `scan_date_time` | datetime | NOW() |
| `pageno` | int | เลขหน้า (ภาพเดี่ยว = 1) |
| `scan_image` | longblob | ข้อมูลภาพ |
| `image_type` | char(3) | JPG / PNG |
| `vn` | varchar(13) | → ovst.vn |
| `scan_type_id` | int | → scan_type |
| `officer_id` | int | **BMS Session id — ผู้สแกน** → officer.officer_id |
| `check_right` | char(1) | 'N' |
| `send_datetime` | datetime | (sync image server) ปล่อย NULL |

### `officer` — เจ้าหน้าที่ (BMS Session)
ใช้ใน `GET /api/officer/:id` — คอลัมน์หลัก: `officer_id` (PK), `officer_name`, `officer_login_name`, `officer_pname/fname/lname`, `officer_active`

### ตารางอ้างอิงอื่น (JOIN ใน `/api/ovst`)
`patient`, `ovst`, `vn_stat`, `spclty`, `doctor`, `kskdepartment`, `icd101`, `visit_protect`, `scan_type`

---

## 5. API Endpoints

| Method | Endpoint | หน้าที่ |
|--------|----------|---------|
| GET | `/api/health` | ตรวจสถานะ |
| GET | `/api/patients/search?q=` | ค้นหาผู้ป่วย |
| GET | `/api/patients/:hn` | ผู้ป่วยตาม HN |
| GET | `/api/ovst?hn=&staff=` | รายการ Visit (กรอง visit_protect ด้วย staff) |
| GET | `/api/visit/check-protection?hn=&staff=` | VN ที่ถูกป้องกัน |
| GET | `/api/officer/:id` | **ดึงข้อมูลเจ้าหน้าที่จาก BMS Session id** |
| GET | `/api/scan_type` | ประเภทเอกสาร |
| GET | `/api/opdscan?hn=&vn=` | รูปสแกน |
| GET | `/api/opdscan/:id/image?format=base64` | ดึงรูป (base64/binary) |
| POST | `/api/opdscan/upload` | อัปโหลดรูป (multipart: vn, hn, scan_type_id, officer_id, image) |
| DELETE | `/api/opdscan/:id` | ลบรูป |

---

## 6. ⚠️ สิ่งที่ git ไม่เก็บ — ต้องจัดการเอง

| ไฟล์/โฟลเดอร์ | ทำอย่างไร |
|---------------|-----------|
| `api-server/.env` | มีรหัสผ่าน DB + IP — **ก็อปไปเอง** หรือสร้างใหม่จาก `.env.example` |
| `api-server/node_modules/` | **ไม่ต้องก็อป** — `npm install` ใหม่ |
| `build/`, `.dart_tool/` | ไม่ต้องก็อป — Flutter สร้างเอง |
| `nul` | ไฟล์ขยะ — ลบได้ |

> หมายเหตุ: ขณะส่งมอบ โปรเจกต์มี git แค่ commit แรก งานที่เหลือยังไม่ commit
> ถ้าจะใช้ git ให้สร้าง `api-server/.gitignore` (`node_modules/`, `.env`, `uploads/`) ก่อน `git add -A`

---

## 7. การออกแบบ BMS Session (สำคัญต่อการทำต่อ)

"BMS Session id" = เจ้าหน้าที่ที่ล็อกอิน — **ไม่มีตาราง `bms_session` ใน HOSxP** แยกเป็น 2 ค่า:

| ค่า | ชนิด | ที่มา | ใช้ทำอะไร |
|-----|------|------|-----------|
| `officerId` | int | `officer.officer_id` | บันทึก `opdscan.officer_id` (ใครสแกน) |
| `staff` | string | `officer.officer_login_name` | ส่ง `?staff=` ตรวจ `visit_protect.protect_staff` |

การไหล: Settings → ConnectionProvider (SharedPreferences: `bms_officer_id`, `bms_staff`) → `ApiConstants` (set ตอน start + ตอน save) → `ApiService`
กรอก Officer ID เดียว กด 🔍 → ดึง `officer_name` + `officer_login_name` (auto-fill staff)

> ⚠️ ก่อนหน้านี้เคยลองใช้คอลัมน์ `staff` บน opdscan — **ผิด** เพราะตารางจริงไม่มี (มี officer_id) อย่าเปลี่ยนกลับ

---

## 8. รองรับมือถือ/แท็บเล็ต

`lib/features/home/screens/home_screen.dart` ตัดสินใจที่ breakpoint **900px**:
- **มือถือ (<900):** push navigation เดิม (PatientSearch → VisitSelection → CameraUpload)
- **แท็บเล็ต (≥900):** master-detail — ซ้าย รายชื่อผู้ป่วย (380px) | ขวา inner Navigator (visit → ถ่ายภาพ → ดูรูป)
- `PatientSearchScreen` รับ `onPatientSelected` (มี = tablet callback, ไม่มี = push เดิม)
- หน้า gallery ใช้ `SliverGridDelegateWithMaxCrossAxisExtent` (220px) ปรับคอลัมน์ตามพื้นที่จริง
- หน้า Settings จำกัดกว้าง 640px บนจอกว้าง

---

## 9. งานต่อไปที่แนะนำ (TODO)

- [ ] **หน้า Login จริง** — ให้ resolve `loginname` → `officer_id` อัตโนมัติ แทนการกรอก Officer ID เอง
- [ ] แสดงชื่อผู้สแกน (officer_name) บนการ์ดรูปในหน้า gallery (ตอนนี้มีแค่ officer_id)
- [ ] รองรับอัปโหลดหลายหน้า (ใช้ `pageno` > 1)
- [ ] sync ไป image server (เติม `send_datetime`)
- [ ] ทดสอบ end-to-end กับ HOSxP จริง (ยังทดสอบแค่ syntax/analyze)

---

## 10. ทดสอบ/ตรวจสอบ

```bash
flutter analyze lib          # วิเคราะห์โค้ด (มี 2 warning เดิมที่ไม่กระทบ)
node --check api-server/server.js   # ตรวจ syntax backend
```
