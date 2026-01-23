import 'package:flutter/foundation.dart';
import '../../../core/models/visit_model.dart';
import '../../../core/services/mock_api_service.dart';

class VisitProvider extends ChangeNotifier {
  // ใช้ MockApiService สำหรับทดสอบ
  final MockApiService _apiService = MockApiService();

  List<Visit> _visits = [];
  Visit? _selectedVisit;
  bool _isLoading = false;
  String? _error;

  List<Visit> get visits => _visits;
  Visit? get selectedVisit => _selectedVisit;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load visits for patient
  Future<void> loadVisits(String hn) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _visits = await _apiService.getPatientVisits(hn);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _visits = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // Select visit
  void selectVisit(Visit visit) {
    _selectedVisit = visit;
    notifyListeners();
  }

  // Clear selection
  void clearSelection() {
    _selectedVisit = null;
    notifyListeners();
  }

  // Reset all
  void reset() {
    _visits = [];
    _selectedVisit = null;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
