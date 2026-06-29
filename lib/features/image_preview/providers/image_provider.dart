import 'package:flutter/foundation.dart';
import '../../../core/models/opd_scan_model.dart';
import '../../../core/services/api_service.dart';

class PatientImageProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<OpdScan> _scans = [];
  bool _isLoading = false;
  String? _error;

  List<OpdScan> get scans => _scans;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load patient scans
  Future<void> loadScans(String hn, {String? vn}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _scans = await _apiService.getPatientScans(hn, vn: vn);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _scans = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // Refresh scans
  Future<void> refreshScans(String hn, {String? vn}) async {
    await loadScans(hn, vn: vn);
  }

  // Delete scan
  Future<bool> deleteScan(int scanId, String hn, {String? vn}) async {
    try {
      final success = await _apiService.deleteScan(scanId);
      if (success) {
        await refreshScans(hn, vn: vn);
      }
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Filter scans by type
  List<OpdScan> filterByType(int scanTypeId) {
    return _scans.where((scan) => scan.scanTypeId == scanTypeId).toList();
  }

  // Get scans grouped by date
  Map<String, List<OpdScan>> get scansByDate {
    final Map<String, List<OpdScan>> grouped = {};
    for (final scan in _scans) {
      // Extract date from scanDatetime (format: "2026-01-23 09:35:00" or "2026-01-23T09:35:00")
      String date = 'Unknown';
      if (scan.scanDatetime != null && scan.scanDatetime!.isNotEmpty) {
        final datetime = scan.scanDatetime!;
        if (datetime.contains('T')) {
          date = datetime.split('T')[0];
        } else if (datetime.contains(' ')) {
          date = datetime.split(' ')[0];
        } else {
          date = datetime;
        }
      }
      if (!grouped.containsKey(date)) {
        grouped[date] = [];
      }
      grouped[date]!.add(scan);
    }
    return grouped;
  }

  // Reset
  void reset() {
    _scans = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
