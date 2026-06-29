import 'dart:io';
import '../models/patient_model.dart';
import '../models/visit_model.dart';
import '../models/scan_type_model.dart';
import '../models/opd_scan_model.dart';

/// Mock API Service for testing without real backend
class MockApiService {
  static final MockApiService _instance = MockApiService._internal();
  factory MockApiService() => _instance;
  MockApiService._internal();

  // Mock Patients Data
  final List<Patient> _mockPatients = [
    Patient(
      hn: '6701001',
      firstName: 'สมชาย',
      lastName: 'ใจดี',
      birthDate: '1985-03-15',
      gender: 'M',
      idCard: '1234567890123',
      phoneNumber: '081-234-5678',
    ),
    Patient(
      hn: '6701002',
      firstName: 'สมหญิง',
      lastName: 'รักเรียน',
      birthDate: '1990-07-22',
      gender: 'F',
      idCard: '1234567890124',
      phoneNumber: '089-876-5432',
    ),
    Patient(
      hn: '6701003',
      firstName: 'วิชัย',
      lastName: 'สุขสันต์',
      birthDate: '1978-11-08',
      gender: 'M',
      idCard: '1234567890125',
      phoneNumber: '086-111-2222',
    ),
    Patient(
      hn: '6701004',
      firstName: 'มาลี',
      lastName: 'ดอกไม้',
      birthDate: '1995-01-30',
      gender: 'F',
      idCard: '1234567890126',
      phoneNumber: '095-333-4444',
    ),
    Patient(
      hn: '6701005',
      firstName: 'ประยุทธ์',
      lastName: 'มั่นคง',
      birthDate: '1970-05-12',
      gender: 'M',
      idCard: '1234567890127',
      phoneNumber: '082-555-6666',
    ),
  ];

  // Mock Visits Data
  final Map<String, List<Visit>> _mockVisits = {
    '6701001': [
      Visit(
        vn: 'VN67010001',
        hn: '6701001',
        visitDate: '2026-01-23',
        visitTime: '09:30',
        spcltyName: 'อายุรกรรม',
        doctorName: 'นพ.สมศักดิ์ รักษาดี',
        diagnosisName: 'ไข้ ปวดหัว',
      ),
      Visit(
        vn: 'VN67010002',
        hn: '6701001',
        visitDate: '2026-01-20',
        visitTime: '14:00',
        spcltyName: 'ศัลยกรรม',
        doctorName: 'นพ.วิชัย ผ่าตัดเก่ง',
        diagnosisName: 'ปวดท้อง',
      ),
    ],
    '6701002': [
      Visit(
        vn: 'VN67020001',
        hn: '6701002',
        visitDate: '2026-01-23',
        visitTime: '10:00',
        spcltyName: 'สูตินรีเวช',
        doctorName: 'พญ.สมหญิง ใจดี',
        diagnosisName: 'ตรวจครรภ์',
      ),
    ],
    '6701003': [
      Visit(
        vn: 'VN67030001',
        hn: '6701003',
        visitDate: '2026-01-22',
        visitTime: '11:30',
        spcltyName: 'กระดูกและข้อ',
        doctorName: 'นพ.แข็งแรง กระดูกดี',
        diagnosisName: 'ปวดเข่า',
      ),
    ],
    '6701004': [
      Visit(
        vn: 'VN67040001',
        hn: '6701004',
        visitDate: '2026-01-23',
        visitTime: '08:30',
        spcltyName: 'ผิวหนัง',
        doctorName: 'พญ.ผิวสวย ใสกิ๊ก',
        diagnosisName: 'ผื่นคัน',
      ),
      Visit(
        vn: 'VN67040002',
        hn: '6701004',
        visitDate: '2026-01-21',
        visitTime: '13:00',
        spcltyName: 'ตา',
        doctorName: 'นพ.ตาดี เห็นชัด',
        diagnosisName: 'ตาพร่ามัว',
      ),
      Visit(
        vn: 'VN67040003',
        hn: '6701004',
        visitDate: '2026-01-18',
        visitTime: '09:00',
        spcltyName: 'หู คอ จมูก',
        doctorName: 'นพ.หูดี ฟังชัด',
        diagnosisName: 'คัดจมูก',
      ),
    ],
    '6701005': [
      Visit(
        vn: 'VN67050001',
        hn: '6701005',
        visitDate: '2026-01-23',
        visitTime: '15:30',
        spcltyName: 'หัวใจ',
        doctorName: 'นพ.หัวใจ แข็งแรง',
        diagnosisName: 'เจ็บหน้าอก',
      ),
    ],
  };

  // Mock Scan Types
  final List<ScanType> _mockScanTypes = [
    ScanType(id: 1, name: 'บัตรประชาชน', description: 'สำเนาบัตรประชาชน'),
    ScanType(id: 2, name: 'ใบสั่งยา', description: 'ใบสั่งยาจากแพทย์'),
    ScanType(id: 3, name: 'ผลตรวจเลือด', description: 'ผลการตรวจเลือด'),
    ScanType(id: 4, name: 'X-Ray', description: 'ภาพถ่าย X-Ray'),
    ScanType(id: 5, name: 'ใบรับรองแพทย์', description: 'ใบรับรองแพทย์'),
    ScanType(id: 6, name: 'ใบส่งตัว', description: 'ใบส่งตัวผู้ป่วย'),
    ScanType(id: 7, name: 'เอกสารประกัน', description: 'เอกสารเคลมประกัน'),
    ScanType(id: 8, name: 'อื่นๆ', description: 'เอกสารอื่นๆ'),
  ];

  // Mock Scans (stored in memory)
  final List<OpdScan> _mockScans = [
    OpdScan(
      id: 1,
      vn: 'VN67010001',
      hn: '6701001',
      scanTypeId: 1,
      scanTypeName: 'บัตรประชาชน',
      imageType: 'JPG',
      scanDatetime: '2026-01-23 09:35:00',
      officerId: 1,
    ),
    OpdScan(
      id: 2,
      vn: 'VN67010001',
      hn: '6701001',
      scanTypeId: 3,
      scanTypeName: 'ผลตรวจเลือด',
      imageType: 'JPG',
      scanDatetime: '2026-01-23 09:40:00',
      officerId: 1,
    ),
    OpdScan(
      id: 3,
      vn: 'VN67040001',
      hn: '6701004',
      scanTypeId: 4,
      scanTypeName: 'X-Ray',
      imageType: 'PNG',
      scanDatetime: '2026-01-23 08:45:00',
      officerId: 2,
    ),
  ];

  int _nextScanId = 100;

  // Simulate network delay
  Future<void> _simulateDelay() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  // Patient Search
  Future<List<Patient>> searchPatients(String query) async {
    await _simulateDelay();

    final queryLower = query.toLowerCase();
    return _mockPatients.where((patient) {
      return patient.hn.toLowerCase().contains(queryLower) ||
          patient.firstName.toLowerCase().contains(queryLower) ||
          patient.lastName.toLowerCase().contains(queryLower) ||
          patient.fullName.toLowerCase().contains(queryLower);
    }).toList();
  }

  // Get Patient by HN
  Future<Patient?> getPatientByHn(String hn) async {
    await _simulateDelay();

    try {
      return _mockPatients.firstWhere((p) => p.hn == hn);
    } catch (e) {
      return null;
    }
  }

  // Get Patient Visits
  Future<List<Visit>> getPatientVisits(String hn) async {
    await _simulateDelay();

    return _mockVisits[hn] ?? [];
  }

  // Get Scan Types
  Future<List<ScanType>> getScanTypes() async {
    await _simulateDelay();

    return _mockScanTypes;
  }

  // Get Patient Scans
  Future<List<OpdScan>> getPatientScans(String hn, {String? vn}) async {
    await _simulateDelay();

    return _mockScans.where((scan) {
      if (vn != null && vn.isNotEmpty) {
        return scan.hn == hn && scan.vn == vn;
      }
      return scan.hn == hn;
    }).toList();
  }

  // Upload Image (Mock)
  Future<OpdScan> uploadImage({
    required String vn,
    required String hn,
    required int scanTypeId,
    required File imageFile,
    int? officerId,
  }) async {
    await _simulateDelay();

    final scanType = _mockScanTypes.firstWhere(
      (s) => s.id == scanTypeId,
      orElse: () => ScanType(id: scanTypeId, name: 'Unknown'),
    );

    final now = DateTime.now();
    final newScan = OpdScan(
      id: _nextScanId++,
      vn: vn,
      hn: hn,
      scanTypeId: scanTypeId,
      scanTypeName: scanType.name,
      imageType: 'JPG',
      scanDatetime: '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:00',
      officerId: officerId,
    );

    _mockScans.add(newScan);
    return newScan;
  }

  // Delete Scan
  Future<bool> deleteScan(int scanId) async {
    await _simulateDelay();

    final index = _mockScans.indexWhere((s) => s.id == scanId);
    if (index != -1) {
      _mockScans.removeAt(index);
      return true;
    }
    return false;
  }
}
