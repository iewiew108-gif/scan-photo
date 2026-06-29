import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConnectionProvider extends ChangeNotifier {
  static const String _keyServerIp = 'server_ip';
  static const String _keyServerPort = 'server_port';
  static const String _keyApiPath = 'api_path';
  static const String _keyStaff = 'bms_staff';
  static const String _keyOfficerId = 'bms_officer_id';

  String _serverIp = '192.168.1.100';
  String _serverPort = '3000';
  String _apiPath = '/api';
  String _staff = 'aew';
  int? _officerId;
  bool _isLoading = false;
  bool _isConnected = false;
  String? _connectionError;

  // Getters
  String get serverIp => _serverIp;
  String get serverPort => _serverPort;
  String get apiPath => _apiPath;
  String get staff => _staff;
  int? get officerId => _officerId;
  bool get isLoading => _isLoading;
  bool get isConnected => _isConnected;
  String? get connectionError => _connectionError;

  String get baseUrl => 'http://$_serverIp:$_serverPort$_apiPath';

  // Load settings from SharedPreferences
  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _serverIp = prefs.getString(_keyServerIp) ?? '192.168.1.100';
      _serverPort = prefs.getString(_keyServerPort) ?? '3000';
      _apiPath = prefs.getString(_keyApiPath) ?? '/api';
      _staff = prefs.getString(_keyStaff) ?? 'aew';
      _officerId = prefs.getInt(_keyOfficerId);
    } catch (e) {
      _connectionError = 'ไม่สามารถโหลดการตั้งค่าได้: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Save settings to SharedPreferences
  Future<bool> saveSettings({
    required String serverIp,
    required String serverPort,
    String? apiPath,
    String? staff,
    int? officerId,
  }) async {
    _isLoading = true;
    _connectionError = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyServerIp, serverIp);
      await prefs.setString(_keyServerPort, serverPort);
      if (apiPath != null) {
        await prefs.setString(_keyApiPath, apiPath);
      }
      if (staff != null && staff.trim().isNotEmpty) {
        await prefs.setString(_keyStaff, staff.trim());
      }
      if (officerId != null) {
        await prefs.setInt(_keyOfficerId, officerId);
      }

      _serverIp = serverIp;
      _serverPort = serverPort;
      if (apiPath != null) {
        _apiPath = apiPath;
      }
      if (staff != null && staff.trim().isNotEmpty) {
        _staff = staff.trim();
      }
      if (officerId != null) {
        _officerId = officerId;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _connectionError = 'ไม่สามารถบันทึกการตั้งค่าได้: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Simple connection test using socket
  Future<bool> testConnectionSimple() async {
    _isLoading = true;
    _connectionError = null;
    _isConnected = false;
    notifyListeners();

    try {
      // Just check if we can reach the server
      final socket = await Socket.connect(
        _serverIp,
        int.tryParse(_serverPort) ?? 3000,
        timeout: const Duration(seconds: 5),
      );
      await socket.close();

      _isConnected = true;
      _connectionError = null;
    } on SocketException catch (e) {
      _isConnected = false;
      _connectionError = 'ไม่สามารถเชื่อมต่อ Server ได้\n(${e.message})';
    } on TimeoutException {
      _isConnected = false;
      _connectionError = 'หมดเวลาเชื่อมต่อ (Timeout)';
    } catch (e) {
      _isConnected = false;
      _connectionError = 'เกิดข้อผิดพลาด: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
    return _isConnected;
  }

  void clearError() {
    _connectionError = null;
    notifyListeners();
  }
}
