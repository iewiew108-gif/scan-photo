import 'package:flutter/foundation.dart';
import '../../../core/models/patient_model.dart';
import '../../../core/services/api_service.dart';

class PatientProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Patient> _patients = [];
  Patient? _selectedPatient;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  List<Patient> get patients => _patients;
  Patient? get selectedPatient => _selectedPatient;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInitialized => _isInitialized;

  // โหลดรายการคนไข้ (ตอนเปิดแอป)
  Future<void> loadPatients() async {
    if (_isInitialized) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // เรียก API โดยไม่ส่ง query (จะได้รายการทั้งหมด)
      _patients = await _apiService.searchPatients('');
      _error = null;
      _isInitialized = true;
    } catch (e) {
      _error = e.toString();
      _patients = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // Search patients by HN, AN, or name
  Future<void> searchPatients(String query) async {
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

  // Clear search results and reload patients
  void clearSearch() {
    _isInitialized = false;
    loadPatients();
  }

  // Refresh - reload patients
  Future<void> refresh() async {
    _isInitialized = false;
    await loadPatients();
  }

  // Clear all
  void reset() {
    _patients = [];
    _selectedPatient = null;
    _isLoading = false;
    _error = null;
    _isInitialized = false;
    notifyListeners();
  }
}
