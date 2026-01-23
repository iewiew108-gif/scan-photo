# BMS Photo Application

A Flutter application for patient photo scanning and document management.

## Features

1. **Patient Search** - Search patient by HN or name
2. **Visit Selection** - Select patient visit from `ovst` table
3. **Camera Integration** - Capture photo and save to `opdscan` linked with Visit and Scan_Type
4. **Document Type Selection** - Choose scan type from `scan_type` before saving
5. **Browse Images** - Upload existing images from device and save to `opdscan`
6. **Preview Images** - Display patient's scanned images with metadata (date, officer, type)

## Project Structure

```
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   └── api_constants.dart
│   ├── models/
│   │   ├── patient_model.dart
│   │   ├── visit_model.dart
│   │   ├── scan_type_model.dart
│   │   └── opd_scan_model.dart
│   ├── services/
│   │   └── api_service.dart
│   └── theme/
│       └── app_theme.dart
├── features/
│   ├── patient_search/
│   │   ├── providers/
│   │   ├── screens/
│   │   └── widgets/
│   ├── visit_selection/
│   │   ├── providers/
│   │   ├── screens/
│   │   └── widgets/
│   ├── camera_upload/
│   │   ├── screens/
│   │   └── widgets/
│   ├── document_type/
│   │   ├── providers/
│   │   └── widgets/
│   └── image_preview/
│       ├── providers/
│       ├── screens/
│       └── widgets/
```

## Setup

1. Install Flutter SDK
2. Clone this repository
3. Configure API endpoint in `lib/core/constants/api_constants.dart`
4. Run `flutter pub get`
5. Run `flutter run`

## API Configuration

Update the base URL in `lib/core/constants/api_constants.dart`:

```dart
static const String baseUrl = 'http://your-server-ip:port/api';
```

## Required API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/patients/search?q={query}` | GET | Search patients |
| `/patients/{hn}` | GET | Get patient by HN |
| `/ovst?hn={hn}` | GET | Get patient visits |
| `/scan_type` | GET | Get scan types |
| `/opdscan?hn={hn}&vn={vn}` | GET | Get patient scans |
| `/opdscan/upload` | POST | Upload image (multipart) |
| `/opdscan/{id}` | DELETE | Delete scan |

## UI Theme

- Primary Color: Blue (#1565C0)
- Background: Light Blue (#BBDEFB)
- Optimized for both phone and tablet

## Dependencies

- provider: State management
- http: API calls
- image_picker: Camera and gallery access
- cached_network_image: Image caching
- intl: Date formatting
- path_provider: File path utilities
