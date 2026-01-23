import 'package:flutter/foundation.dart';
import '../../../core/models/patient_model.dart';
import '../../../core/services/mock_api_service.dart';

class PatientProvider extends ChangeNotifier {
  // ใช้ MockApiService สำหรับทดสอบ, เปลี่ยนเป็น ApiService สำหรับ production
  final MockApiService _apiService = MockApiService();

  List<Patient> _patients = [];
  Patient? _selectedPatient;
  bool _isLoading = false;
  String? _error;

  List<Patient> get patients => _patients;
  Patient? get selectedPatient => _selectedPatient;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Search patients by HN or name
  Future<void> searchPatients(String query) async {
    if (query.isEmpty) {
      _patients = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _patients = await _apiService.searchPatients(query);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _patients = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // Get patient by HN
  Future<Patient?> getPatientByHn(String hn) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final patient = await _apiService.getPatientByHn(hn);
      if (patient != null) {
        _selectedPatient = patient;
      }
      _error = null;
      _isLoading = false;
      notifyListeners();
      return patient;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Select patient
  void selectPatient(Patient patient) {
    _selectedPatient = patient;
    notifyListeners();
  }

  // Clear selection
  void clearSelection() {
    _selectedPatient = null;
    notifyListeners();
  }

  // Clear search results
  void clearSearch() {
    _patients = [];
    _error = null;
    notifyListeners();
  }

  // Clear all
  void reset() {
    _patients = [];
    _selectedPatient = null;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
