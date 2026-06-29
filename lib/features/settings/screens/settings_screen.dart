import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/officer_model.dart';
import '../../../core/services/api_service.dart';
import '../providers/connection_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ipController = TextEditingController();
  final _portController = TextEditingController();
  final _apiPathController = TextEditingController();
  final _staffController = TextEditingController();
  final _officerIdController = TextEditingController();

  // BMS Session lookup
  final ApiService _apiService = ApiService();
  Officer? _officer;
  bool _lookingUpOfficer = false;
  String? _officerError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCurrentSettings();
    });
  }

  void _loadCurrentSettings() {
    final provider = context.read<ConnectionProvider>();
    _ipController.text = provider.serverIp;
    _portController.text = provider.serverPort;
    _apiPathController.text = provider.apiPath;
    _staffController.text = provider.staff;
    _officerIdController.text = provider.officerId?.toString() ?? '';
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    _apiPathController.dispose();
    _staffController.dispose();
    _officerIdController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ConnectionProvider>();
    final success = await provider.saveSettings(
      serverIp: _ipController.text.trim(),
      serverPort: _portController.text.trim(),
      apiPath: _apiPathController.text.trim(),
      staff: _staffController.text.trim(),
      officerId: int.tryParse(_officerIdController.text.trim()),
    );

    // Sync ลง ApiConstants ทันที (ไม่ต้อง restart แอป)
    ApiConstants.setBaseUrl(provider.baseUrl);
    ApiConstants.setStaff(provider.staff);
    ApiConstants.setOfficerId(provider.officerId);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('บันทึกการตั้งค่าสำเร็จ'),
            backgroundColor: AppTheme.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.connectionError ?? 'บันทึกไม่สำเร็จ'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _testConnection() async {
    if (!_formKey.currentState!.validate()) return;

    // Save first, then test
    final provider = context.read<ConnectionProvider>();
    await provider.saveSettings(
      serverIp: _ipController.text.trim(),
      serverPort: _portController.text.trim(),
      apiPath: _apiPathController.text.trim(),
      staff: _staffController.text.trim(),
      officerId: int.tryParse(_officerIdController.text.trim()),
    );

    // Sync ลง ApiConstants ทันที (ไม่ต้อง restart แอป)
    ApiConstants.setBaseUrl(provider.baseUrl);
    ApiConstants.setStaff(provider.staff);
    ApiConstants.setOfficerId(provider.officerId);

    final success = await provider.testConnectionSimple();

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('เชื่อมต่อ Server สำเร็จ'),
              ],
            ),
            backgroundColor: AppTheme.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(provider.connectionError ?? 'เชื่อมต่อไม่สำเร็จ'),
                ),
              ],
            ),
            backgroundColor: AppTheme.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  // ดึงข้อมูลเจ้าหน้าที่จาก BMS Session id (officer_id)
  Future<void> _lookupOfficer() async {
    final id = int.tryParse(_officerIdController.text.trim());
    if (id == null) {
      setState(() {
        _officer = null;
        _officerError = 'กรุณาระบุ Officer ID เป็นตัวเลขก่อน';
      });
      return;
    }

    // ใช้ค่า server ที่กรอกอยู่ปัจจุบันในการดึงข้อมูล
    final ip = _ipController.text.trim();
    final port = _portController.text.trim();
    final path = _apiPathController.text.trim();
    ApiConstants.setBaseUrl('http://$ip:$port$path');

    setState(() {
      _lookingUpOfficer = true;
      _officerError = null;
      _officer = null;
    });

    try {
      final officer = await _apiService.getOfficer(id);
      if (!mounted) return;
      setState(() {
        _lookingUpOfficer = false;
        if (officer == null) {
          _officerError = 'ไม่พบเจ้าหน้าที่ ID: $id';
        } else {
          _officer = officer;
          // auto-fill login name (staff) สำหรับตรวจ visit_protect
          if (officer.loginName != null && officer.loginName!.isNotEmpty) {
            _staffController.text = officer.loginName!;
          }
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _lookingUpOfficer = false;
        _officerError = 'ดึงข้อมูลไม่สำเร็จ: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ตั้งค่าการเชื่อมต่อ'),
      ),
      body: Consumer<ConnectionProvider>(
        builder: (context, provider, child) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Card
                  _buildHeaderCard(),
                  const SizedBox(height: 24),

                  // Connection Settings Card
                  _buildConnectionCard(),
                  const SizedBox(height: 24),

                  // Status Card
                  _buildStatusCard(provider),
                  const SizedBox(height: 24),

                  // Action Buttons
                  _buildActionButtons(provider),
                ],
              ),
            ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryBlue, AppTheme.primaryBlue.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.wifi, color: Colors.white, size: 40),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Connection Gateway',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'ตั้งค่า IP และ Port ของ Server\nในวง WiFi เดียวกัน',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
          const Row(
            children: [
              Icon(Icons.settings_ethernet, color: AppTheme.primaryBlue),
              SizedBox(width: 8),
              Text(
                'Server Settings',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Server IP
          TextFormField(
            controller: _ipController,
            decoration: const InputDecoration(
              labelText: 'Server IP Address',
              hintText: 'เช่น 192.168.1.100',
              prefixIcon: Icon(Icons.computer),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'กรุณาระบุ IP Address';
              }
              // Basic IP validation
              final ipRegex = RegExp(
                r'^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$',
              );
              if (!ipRegex.hasMatch(value)) {
                return 'IP Address ไม่ถูกต้อง';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Server Port
          TextFormField(
            controller: _portController,
            decoration: const InputDecoration(
              labelText: 'Port',
              hintText: 'เช่น 3000',
              prefixIcon: Icon(Icons.numbers),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'กรุณาระบุ Port';
              }
              final port = int.tryParse(value);
              if (port == null || port < 1 || port > 65535) {
                return 'Port ต้องอยู่ระหว่าง 1-65535';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // API Path
          TextFormField(
            controller: _apiPathController,
            decoration: const InputDecoration(
              labelText: 'API Path',
              hintText: 'เช่น /api',
              prefixIcon: Icon(Icons.api),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value != null && value.isNotEmpty && !value.startsWith('/')) {
                return 'API Path ต้องขึ้นต้นด้วย /';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // BMS Session - ชื่อผู้ใช้ที่ล็อกอิน (HOSxP loginname)
          TextFormField(
            controller: _staffController,
            decoration: const InputDecoration(
              labelText: 'ชื่อผู้ใช้ (BMS Login)',
              hintText: 'เช่น aew (ชื่อล็อกอิน HOSxP)',
              helperText: 'ใช้ตรวจสิทธิ์การเข้าถึง Visit (visit_protect)',
              prefixIcon: Icon(Icons.badge),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'กรุณาระบุชื่อผู้ใช้ (BMS Login)';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // BMS Session id - รหัสเจ้าหน้าที่ผู้สแกน (officer_id)
          TextFormField(
            controller: _officerIdController,
            decoration: InputDecoration(
              labelText: 'Officer ID (BMS Session)',
              hintText: 'เช่น 1 (รหัสเจ้าหน้าที่ HOSxP)',
              helperText: 'บันทึกว่าใครเป็นผู้สแกน (opdscan.officer_id)',
              prefixIcon: const Icon(Icons.person_pin),
              border: const OutlineInputBorder(),
              // ปุ่มดึงข้อมูลเจ้าหน้าที่จาก BMS Session id
              suffixIcon: _lookingUpOfficer
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : IconButton(
                      icon: const Icon(Icons.search),
                      tooltip: 'ดึงข้อมูลเจ้าหน้าที่',
                      onPressed: _lookupOfficer,
                    ),
            ),
            keyboardType: TextInputType.number,
            onFieldSubmitted: (_) => _lookupOfficer(),
            validator: (value) {
              if (value != null && value.trim().isNotEmpty &&
                  int.tryParse(value.trim()) == null) {
                return 'Officer ID ต้องเป็นตัวเลข';
              }
              return null;
            },
          ),

          // แสดงผลข้อมูลเจ้าหน้าที่ที่ดึงมา
          if (_officer != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.success),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_user, color: AppTheme.success),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _officer!.officerName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'ID: ${_officer!.officerId}'
                          '${_officer!.loginName != null ? '  •  login: ${_officer!.loginName}' : ''}'
                          '${_officer!.isActive ? '' : '  •  (ปิดใช้งาน)'}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_officerError != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.error),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppTheme.error),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _officerError!,
                      style: const TextStyle(color: AppTheme.error, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusCard(ConnectionProvider provider) {
    final isConnected = provider.isConnected;
    final hasError = provider.connectionError != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isConnected
            ? AppTheme.success.withOpacity(0.1)
            : hasError
                ? AppTheme.error.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isConnected
              ? AppTheme.success
              : hasError
                  ? AppTheme.error
                  : Colors.grey,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isConnected
                ? Icons.check_circle
                : hasError
                    ? Icons.error
                    : Icons.info_outline,
            color: isConnected
                ? AppTheme.success
                : hasError
                    ? AppTheme.error
                    : Colors.grey,
            size: 32,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isConnected
                      ? 'เชื่อมต่อสำเร็จ'
                      : hasError
                          ? 'เชื่อมต่อไม่สำเร็จ'
                          : 'ยังไม่ได้ทดสอบการเชื่อมต่อ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isConnected
                        ? AppTheme.success
                        : hasError
                            ? AppTheme.error
                            : Colors.grey[700],
                  ),
                ),
                if (hasError) ...[
                  const SizedBox(height: 4),
                  Text(
                    provider.connectionError!,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.error.withOpacity(0.8),
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  'URL: ${provider.baseUrl}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(ConnectionProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Test Connection Button
        ElevatedButton.icon(
          onPressed: provider.isLoading ? null : _testConnection,
          icon: provider.isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.wifi_find),
          label: Text(provider.isLoading ? 'กำลังทดสอบ...' : 'ทดสอบการเชื่อมต่อ'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        const SizedBox(height: 12),

        // Save Button
        OutlinedButton.icon(
          onPressed: provider.isLoading ? null : _saveSettings,
          icon: const Icon(Icons.save),
          label: const Text('บันทึกการตั้งค่า'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ],
    );
  }
}
