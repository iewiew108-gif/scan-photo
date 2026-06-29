class ApiConstants {
  // Base URL - Now configured dynamically from ConnectionProvider
  static String _baseUrl = 'http://192.168.1.100:3000/api';

  static String get baseUrl => _baseUrl;

  static void setBaseUrl(String url) {
    _baseUrl = url;
  }

  // BMS Session - ชื่อผู้ใช้ที่ล็อกอิน (HOSxP opduser.loginname / staff)
  // ใช้ตรวจสิทธิ์ visit_protect (เทียบกับ protect_staff)
  static String _staff = 'aew';

  static String get staff => _staff;

  static void setStaff(String value) {
    if (value.trim().isNotEmpty) {
      _staff = value.trim();
    }
  }

  // BMS Session id - รหัสเจ้าหน้าที่ผู้สแกน (HOSxP officer.officer_id)
  // บันทึกลง opdscan.officer_id
  static int? _officerId;

  static int? get officerId => _officerId;

  static void setOfficerId(int? value) {
    _officerId = value;
  }

  // Endpoints
  static const String patients = '/patients';
  static const String patientSearch = '/patients/search';
  static const String visits = '/ovst';
  static const String scanTypes = '/scan_type';
  static const String officer = '/officer';
  static const String opdScan = '/opdscan';
  static const String uploadImage = '/opdscan/upload';
  static const String health = '/health';

  // Timeouts
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;
}
