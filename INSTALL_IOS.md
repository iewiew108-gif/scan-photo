# วิธีติดตั้ง BMS Photo บน iOS

## ข้อกำหนดเบื้องต้น

### 1. ติดตั้ง Flutter SDK
```bash
# ดาวน์โหลด Flutter SDK จาก https://flutter.dev/docs/get-started/install/macos
# หรือใช้ Homebrew
brew install flutter
```

### 2. ติดตั้ง Xcode
- ดาวน์โหลด Xcode จาก Mac App Store
- เปิด Xcode และยอมรับ License Agreement
- ติดตั้ง Command Line Tools:
```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
```

### 3. ติดตั้ง CocoaPods
```bash
sudo gem install cocoapods
```

## ขั้นตอนการ Build

### 1. Clone โปรเจค (ถ้ายังไม่มี)
```bash
# คัดลอกโฟลเดอร์โปรเจคไปยัง Mac
```

### 2. ติดตั้ง Dependencies
```bash
cd "5 Project[AEW]-BMS Photo-(NEW Project 2026)"
flutter pub get
```

### 3. ติดตั้ง iOS Pods
```bash
cd ios
pod install
cd ..
```

### 4. เปิด Xcode และตั้งค่า Signing
```bash
open ios/Runner.xcworkspace
```

ใน Xcode:
1. เลือก **Runner** ในแถบซ้าย
2. ไปที่ **Signing & Capabilities**
3. เลือก **Team** (Apple Developer Account ของคุณ)
4. แก้ไข **Bundle Identifier** เป็น com.yourcompany.bmsphoto

### 5. เชื่อมต่อ iPhone
- เชื่อมต่อ iPhone กับ Mac ด้วยสาย USB
- ไว้วางใจคอมพิวเตอร์บน iPhone
- เปิด Developer Mode บน iPhone (Settings > Privacy & Security > Developer Mode)

### 6. Build และติดตั้ง

#### วิธีที่ 1: ผ่าน Flutter CLI
```bash
# ดูอุปกรณ์ที่เชื่อมต่อ
flutter devices

# Build และติดตั้ง
flutter run --release
```

#### วิธีที่ 2: ผ่าน Xcode
1. เลือก iPhone ของคุณเป็น Target Device
2. กด **Run** (▶️) หรือ Cmd+R

## การตั้งค่า Permission บน iOS

ไฟล์ `ios/Runner/Info.plist` มีการตั้งค่า Permission ดังนี้:
- **NSCameraUsageDescription**: สิทธิ์ใช้กล้อง
- **NSPhotoLibraryUsageDescription**: สิทธิ์อ่านรูปจากคลัง
- **NSPhotoLibraryAddUsageDescription**: สิทธิ์บันทึกรูปลงคลัง

## แก้ไขปัญหาที่พบบ่อย

### Error: No signing certificate
```bash
# เปิด Xcode และ sign in ด้วย Apple ID
# ไปที่ Xcode > Preferences > Accounts > เพิ่ม Apple ID
```

### Error: Pod install failed
```bash
cd ios
pod deintegrate
pod cache clean --all
pod install
```

### Error: Device not found
```bash
# ตรวจสอบว่า iPhone ไว้วางใจคอมพิวเตอร์แล้ว
# ตรวจสอบว่าเปิด Developer Mode แล้ว
flutter doctor
```

## การ Build IPA สำหรับแจกจ่าย

### Ad-Hoc Distribution
```bash
flutter build ipa --release
```

ไฟล์ IPA จะอยู่ที่:
`build/ios/ipa/bms_photo.ipa`

### TestFlight Distribution
1. สร้าง App ใน App Store Connect
2. ใช้ Xcode Archive และ Upload

## โครงสร้างไฟล์ iOS สำคัญ

```
ios/
├── Runner/
│   ├── Info.plist          # การตั้งค่า App และ Permissions
│   ├── AppDelegate.swift   # Entry point
│   └── Assets.xcassets/    # App Icons
├── Podfile                  # iOS Dependencies
└── Runner.xcworkspace       # Xcode Workspace
```

## ติดต่อสอบถาม
หากพบปัญหา สามารถตรวจสอบ:
```bash
flutter doctor -v
```
