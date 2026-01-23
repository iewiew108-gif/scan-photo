# คู่มือการ Build โปรเจค BMS Photo

## ขั้นตอนที่ 1: ติดตั้ง Flutter SDK

### สำหรับ Windows
1. ดาวน์โหลด Flutter SDK จาก: https://docs.flutter.dev/get-started/install/windows
2. แตกไฟล์ไปที่ `C:\flutter`
3. เพิ่ม `C:\flutter\bin` ลงใน System PATH:
   - กด Windows + X → System → Advanced system settings → Environment Variables
   - แก้ไข Path → เพิ่ม `C:\flutter\bin`
4. เปิด Command Prompt ใหม่และทดสอบ:
```cmd
flutter --version
flutter doctor
```

### สำหรับ macOS
```bash
# ใช้ Homebrew
brew install flutter

# หรือดาวน์โหลดจาก https://docs.flutter.dev/get-started/install/macos
```

## ขั้นตอนที่ 2: ติดตั้ง Dependencies

```bash
cd "d:\1. Project Test claude Rattanaporn\2.2 เขียนเล่น ๆ\5 Project[AEW]-BMS Photo-(NEW Project 2026)"
flutter pub get
```

## ขั้นตอนที่ 3: Build สำหรับแต่ละ Platform

### Android APK
```bash
# Debug APK (สำหรับทดสอบ)
flutter build apk --debug

# Release APK (สำหรับใช้งานจริง)
flutter build apk --release
```

ไฟล์ APK จะอยู่ที่: `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (สำหรับ Play Store)
```bash
flutter build appbundle --release
```

### iOS (ต้องทำบน Mac)
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## ขั้นตอนที่ 4: ติดตั้งบนอุปกรณ์

### Android
```bash
# ดูอุปกรณ์ที่เชื่อมต่อ
flutter devices

# ติดตั้งและรัน
flutter run --release
```

### iOS (ดูรายละเอียดใน INSTALL_IOS.md)
```bash
cd ios && pod install && cd ..
flutter run --release
```

## การ Push ไป GitHub

### 1. สร้าง Repository บน GitHub
- ไปที่ https://github.com/new
- ตั้งชื่อ Repository: `bms-photo`
- เลือก Private หรือ Public
- คลิก "Create repository"

### 2. Initialize Git และ Push
```bash
cd "d:\1. Project Test claude Rattanaporn\2.2 เขียนเล่น ๆ\5 Project[AEW]-BMS Photo-(NEW Project 2026)"

# Initialize git
git init

# เพิ่มไฟล์ทั้งหมด
git add .

# Commit
git commit -m "Initial commit: BMS Photo Flutter App"

# เพิ่ม Remote (แทน YOUR_USERNAME ด้วย username ของคุณ)
git remote add origin https://github.com/YOUR_USERNAME/bms-photo.git

# Push
git push -u origin main
```

## ตรวจสอบปัญหา

```bash
# ตรวจสอบการติดตั้ง Flutter
flutter doctor -v

# ล้าง Cache และ Build ใหม่
flutter clean
flutter pub get
flutter build apk --release
```

## ข้อกำหนดระบบ

- Flutter SDK 3.16+
- Dart SDK 3.2+
- Android Studio (สำหรับ Android)
- Xcode 15+ (สำหรับ iOS, Mac เท่านั้น)
