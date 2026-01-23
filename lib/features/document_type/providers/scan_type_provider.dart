import 'package:flutter/foundation.dart';
import '../../../core/models/scan_type_model.dart';
import '../../../core/services/mock_api_service.dart';

class ScanTypeProvider extends ChangeNotifier {
  // ใช้ MockApiService สำหรับทดสอบ
  final MockApiService _apiService = MockApiService();

  List<ScanType> _scanTypes = [];
  ScanType? _selectedScanType;
  bool _isLoading = false;
  String? _error;

  List<ScanType> get scanTypes => _scanTypes;
  ScanType? get selectedScanType => _selectedScanType;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load scan types
  Future<void> loadScanTypes() async {
    if (_scanTypes.isNotEmpty) return; // Already loaded

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _scanTypes = await _apiService.getScanTypes();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _scanTypes = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // Force reload
  Future<void> reloadScanTypes() async {
    _scanTypes = [];
    await loadScanTypes();
  }

  // Select scan type
  void selectScanType(ScanType scanType) {
    _selectedScanType = scanType;
    notifyListeners();
  }

  // Clear selection
  void clearSelection() {
    _selectedScanType = null;
    notifyListeners();
  }

  // Reset
  void reset() {
    _selectedScanType = null;
    notifyListeners();
  }
}
