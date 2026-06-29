import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/patient_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/api_constants.dart';
import '../providers/patient_provider.dart';
import '../widgets/patient_search_bar.dart';
import '../widgets/patient_list_item.dart';
import '../../visit_selection/screens/visit_selection_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../settings/providers/connection_provider.dart';

class PatientSearchScreen extends StatefulWidget {
  /// ถ้ากำหนด - เมื่อเลือกผู้ป่วยจะเรียก callback แทนการ push หน้าใหม่
  /// (ใช้สำหรับ layout master-detail บนแท็บเล็ต)
  final void Function(Patient patient)? onPatientSelected;

  const PatientSearchScreen({super.key, this.onPatientSelected});

  @override
  State<PatientSearchScreen> createState() => _PatientSearchScreenState();
}

class _PatientSearchScreenState extends State<PatientSearchScreen> {
  @override
  void initState() {
    super.initState();
    // โหลดรายการคนไข้เมื่อเปิดแอป
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PatientProvider>().loadPatients();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BMS Photo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<PatientProvider>().refresh();
            },
            tooltip: 'รีเฟรช',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
              // Update API base URL after returning from settings
              if (context.mounted) {
                final provider = context.read<ConnectionProvider>();
                ApiConstants.setBaseUrl(provider.baseUrl);
                // Reload patients after settings change
                context.read<PatientProvider>().refresh();
              }
            },
            tooltip: 'ตั้งค่าการเชื่อมต่อ',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header - แสดงจำนวนคนไข้
          Consumer<PatientProvider>(
            builder: (context, provider, child) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: AppTheme.primaryBlue.withOpacity(0.1),
                child: Row(
                  children: [
                    Icon(Icons.people, size: 18, color: AppTheme.primaryBlue),
                    const SizedBox(width: 8),
                    Text(
                      'จำนวนคนไข้: ${provider.patients.length} ราย',
                      style: TextStyle(
                        color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: PatientSearchBar(
              hintText: 'ค้นหา HN, ชื่อ-นามสกุล, CID',
              onSearch: (query) {
                context.read<PatientProvider>().searchPatients(query);
              },
              onClear: () {
                context.read<PatientProvider>().clearSearch();
              },
            ),
          ),
          // Patient List
          Expanded(
            child: Consumer<PatientProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: AppTheme.primaryBlue,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'กำลังโหลดข้อมูล...',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  );
                }

                if (provider.error != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: AppTheme.error,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'เกิดข้อผิดพลาด',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.error,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            provider.error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppTheme.textSecondary),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () {
                              provider.refresh();
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('ลองใหม่'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (provider.patients.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_off,
                          size: 80,
                          color: AppTheme.primaryBlue.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'ไม่พบข้อมูลคนไข้',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'ลองค้นหาด้วย HN / ชื่อ / CID',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            provider.refresh();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('รีเฟรช'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.refresh(),
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: provider.patients.length,
                    itemBuilder: (context, index) {
                      final patient = provider.patients[index];
                      return PatientListItem(
                        patient: patient,
                        isSelected: provider.selectedPatient?.hn == patient.hn,
                        onTap: () {
                          provider.selectPatient(patient);
                          if (widget.onPatientSelected != null) {
                            // Tablet: ส่งให้ pane ขวาจัดการ
                            widget.onPatientSelected!(patient);
                          } else {
                            // มือถือ: push หน้า visit ตามเดิม
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => VisitSelectionScreen(
                                  patient: patient,
                                ),
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
