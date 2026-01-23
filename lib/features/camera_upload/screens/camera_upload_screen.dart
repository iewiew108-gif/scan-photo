import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/models/patient_model.dart';
import '../../../core/models/visit_model.dart';
import '../../../core/models/scan_type_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/mock_api_service.dart';
import '../../document_type/providers/scan_type_provider.dart';
import '../../document_type/widgets/scan_type_dropdown.dart';
import '../../image_preview/screens/image_preview_screen.dart';
import '../widgets/image_preview_card.dart';

class CameraUploadScreen extends StatefulWidget {
  final Patient patient;
  final Visit visit;

  const CameraUploadScreen({
    super.key,
    required this.patient,
    required this.visit,
  });

  @override
  State<CameraUploadScreen> createState() => _CameraUploadScreenState();
}

class _CameraUploadScreenState extends State<CameraUploadScreen> {
  final ImagePicker _picker = ImagePicker();
  // ใช้ MockApiService สำหรับทดสอบ
  final MockApiService _apiService = MockApiService();

  File? _selectedImage;
  ScanType? _selectedScanType;
  bool _isUploading = false;
  String? _uploadError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScanTypeProvider>().loadScanTypes();
    });
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (photo != null) {
        setState(() {
          _selectedImage = File(photo.path);
          _uploadError = null;
        });
      }
    } catch (e) {
      _showError('ไม่สามารถถ่ายภาพได้: $e');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _uploadError = null;
        });
      }
    } catch (e) {
      _showError('ไม่สามารถเลือกรูปภาพได้: $e');
    }
  }

  Future<void> _uploadImage() async {
    if (_selectedImage == null) {
      _showError('กรุณาเลือกหรือถ่ายรูปภาพ');
      return;
    }

    if (_selectedScanType == null) {
      _showError('กรุณาเลือกประเภทเอกสาร');
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadError = null;
    });

    try {
      await _apiService.uploadImage(
        vn: widget.visit.vn,
        hn: widget.patient.hn,
        scanTypeId: _selectedScanType!.id,
        imageFile: _selectedImage!,
      );

      if (mounted) {
        _showSuccess('อัพโหลดรูปภาพสำเร็จ');
        setState(() {
          _selectedImage = null;
          _isUploading = false;
        });
        // ไม่ clear ค่าประเภทเอกสาร - ให้จำค่าไว้สำหรับการอัพโหลดครั้งต่อไป
        // context.read<ScanTypeProvider>().clearSelection();
      }
    } catch (e) {
      setState(() {
        _uploadError = e.toString();
        _isUploading = false;
      });
      _showError('อัพโหลดไม่สำเร็จ: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.error,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  void _clearImage() {
    setState(() {
      _selectedImage = null;
      _uploadError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ถ่ายภาพ / อัพโหลด'),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ImagePreviewScreen(
                    patient: widget.patient,
                    visit: widget.visit,
                  ),
                ),
              );
            },
            tooltip: 'ดูรูปภาพ',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Patient & Visit Info
            _buildInfoCard(),
            const SizedBox(height: 16),

            // Scan Type Selector
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ScanTypeDropdown(
                onSelected: (scanType) {
                  setState(() {
                    _selectedScanType = scanType;
                  });
                },
              ),
            ),
            const SizedBox(height: 16),

            // Image Preview or Capture Area
            _selectedImage != null
                ? ImagePreviewCard(
                    imageFile: _selectedImage!,
                    onRemove: _clearImage,
                  )
                : _buildCaptureArea(),
            const SizedBox(height: 16),

            // Action Buttons
            _buildActionButtons(),

            // Upload Button
            if (_selectedImage != null) ...[
              const SizedBox(height: 16),
              _buildUploadButton(),
            ],

            // Error Message
            if (_uploadError != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.error),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error, color: AppTheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _uploadError!,
                        style: TextStyle(color: AppTheme.error),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.primaryBlue,
                child: Text(
                  widget.patient.firstName.isNotEmpty
                      ? widget.patient.firstName[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.patient.fullName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildTag('HN: ${widget.patient.hn}'),
                        const SizedBox(width: 8),
                        _buildTag('VN: ${widget.visit.vn}'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.visit.department != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.local_hospital, size: 16, color: AppTheme.textSecondary),
                const SizedBox(width: 4),
                Text(
                  widget.visit.department!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCaptureArea() {
    return Container(
      height: 250,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryBlue.withOpacity(0.3),
          width: 2,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_a_photo,
            size: 64,
            color: AppTheme.primaryBlue.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'ถ่ายภาพหรือเลือกจากคลัง',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'รองรับไฟล์ JPG, PNG',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isUploading ? null : _takePhoto,
            icon: const Icon(Icons.camera_alt),
            label: const Text('ถ่ายภาพ'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _isUploading ? null : _pickFromGallery,
            icon: const Icon(Icons.photo_library),
            label: const Text('เลือกจากคลัง'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadButton() {
    return ElevatedButton.icon(
      onPressed: _isUploading ? null : _uploadImage,
      icon: _isUploading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.cloud_upload),
      label: Text(_isUploading ? 'กำลังอัพโหลด...' : 'บันทึกรูปภาพ'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.success,
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
    );
  }
}
