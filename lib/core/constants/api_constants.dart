class ApiConstants {
  // Base URL - Configure this for your server
  static const String baseUrl = 'http://your-server-ip:port/api';

  // Endpoints
  static const String patients = '/patients';
  static const String patientSearch = '/patients/search';
  static const String visits = '/ovst';
  static const String scanTypes = '/scan_type';
  static const String opdScan = '/opdscan';
  static const String uploadImage = '/opdscan/upload';

  // Timeouts
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;
}
