import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/patient_model.dart';
import '../models/visit_model.dart';
import '../models/scan_type_model.dart';
import '../models/opd_scan_model.dart';
import '../models/officer_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Patient Search
  Future<List<Patient>> searchPatients(String query) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.patientSearch}?q=$query'),
        headers: _headers,
      ).timeout(const Duration(milliseconds: ApiConstants.connectionTimeout));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Patient.fromJson(json)).toList();
      } else {
        throw Exception('Failed to search patients: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error searching patients: $e');
    }
  }

  // Get Patient by HN
  Future<Patient?> getPatientByHn(String hn) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.patients}/$hn'),
        headers: _headers,
      ).timeout(const Duration(milliseconds: ApiConstants.connectionTimeout));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Patient.fromJson(data);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to get patient: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting patient: $e');
    }
  }

  // Get Patient Visits
  Future<List<Visit>> getPatientVisits(String hn) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.visits}?hn=$hn&staff=${Uri.encodeComponent(ApiConstants.staff)}'),
        headers: _headers,
      ).timeout(const Duration(milliseconds: ApiConstants.connectionTimeout));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Visit.fromJson(json)).toList();
      } else {
        throw Exception('Failed to get visits: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting visits: $e');
    }
  }

  // Get Officer by BMS Session id (officer_id) - ดึงข้อมูลเจ้าหน้าที่
  Future<Officer?> getOfficer(int officerId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.officer}/$officerId'),
        headers: _headers,
      ).timeout(const Duration(milliseconds: ApiConstants.connectionTimeout));

      if (response.statusCode == 200) {
        return Officer.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to get officer: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting officer: $e');
    }
  }

  // Get Scan Types
  Future<List<ScanType>> getScanTypes() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.scanTypes}'),
        headers: _headers,
      ).timeout(const Duration(milliseconds: ApiConstants.connectionTimeout));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => ScanType.fromJson(json)).toList();
      } else {
        throw Exception('Failed to get scan types: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting scan types: $e');
    }
  }

  // Get Patient Scanned Images
  Future<List<OpdScan>> getPatientScans(String hn, {String? vn}) async {
    try {
      String url = '${ApiConstants.baseUrl}${ApiConstants.opdScan}?hn=$hn';
      if (vn != null && vn.isNotEmpty) {
        url += '&vn=$vn';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      ).timeout(const Duration(milliseconds: ApiConstants.connectionTimeout));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => OpdScan.fromJson(json)).toList();
      } else {
        throw Exception('Failed to get scans: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting scans: $e');
    }
  }

  // Upload Image to opdscan table (BLOB)
  Future<OpdScan> uploadImage({
    required String vn,
    required String hn,
    required int scanTypeId,
    required File imageFile,
    int? officerId,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.uploadImage}'),
      );

      request.fields['vn'] = vn;
      request.fields['hn'] = hn;
      request.fields['scan_type_id'] = scanTypeId.toString();
      // BMS Session id - รหัสเจ้าหน้าที่ผู้สแกน (default จาก settings)
      final officer = officerId ?? ApiConstants.officerId;
      if (officer != null) request.fields['officer_id'] = officer.toString();

      request.files.add(await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
      ));

      final streamedResponse = await request.send().timeout(
        const Duration(milliseconds: ApiConstants.receiveTimeout),
      );
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return OpdScan.fromJson(data);
      } else {
        throw Exception('Failed to upload image: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error uploading image: $e');
    }
  }

  // Get Image as Base64
  Future<String?> getImageBase64(int scanId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.opdScan}/$scanId/image?format=base64'),
        headers: _headers,
      ).timeout(const Duration(milliseconds: ApiConstants.receiveTimeout));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['image'];
      } else {
        return null;
      }
    } catch (e) {
      throw Exception('Error getting image: $e');
    }
  }

  // Delete Scan
  Future<bool> deleteScan(int scanId) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.opdScan}/$scanId'),
        headers: _headers,
      ).timeout(const Duration(milliseconds: ApiConstants.connectionTimeout));

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw Exception('Error deleting scan: $e');
    }
  }
}
