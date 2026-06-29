import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/patient_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../patient_search/screens/patient_search_screen.dart';
import '../../visit_selection/providers/visit_provider.dart';
import '../../visit_selection/screens/visit_selection_screen.dart';

/// Breakpoint - จอกว้าง >= 900px ถือเป็นแท็บเล็ต (แสดง 2 pane)
const double kTabletBreakpoint = 900;

/// หน้าหลักแบบ adaptive
/// - มือถือ: ใช้ flow เดิม (push navigation)
/// - แท็บเล็ต: master-detail (รายชื่อผู้ป่วยซ้าย + visit/ถ่ายภาพขวา)
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= kTabletBreakpoint) {
      return const _TabletHome();
    }
    // มือถือ - flow เดิมทั้งหมด
    return const PatientSearchScreen();
  }
}

class _TabletHome extends StatefulWidget {
  const _TabletHome();

  @override
  State<_TabletHome> createState() => _TabletHomeState();
}

class _TabletHomeState extends State<_TabletHome> {
  // Navigator ของ pane ขวา (detail) - ไหล visit -> ถ่ายภาพ -> ดูรูป
  final GlobalKey<NavigatorState> _detailNavKey = GlobalKey<NavigatorState>();

  void _onPatientSelected(Patient patient) {
    // โหลด visit ของผู้ป่วยที่เลือกใน pane ขวา (รีเซ็ต stack)
    context.read<VisitProvider>().loadVisits(patient.hn);
    _detailNavKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => VisitSelectionScreen(patient: patient),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Master pane - รายชื่อผู้ป่วย (คงอยู่ตลอด)
          SizedBox(
            width: 380,
            child: PatientSearchScreen(
              onPatientSelected: _onPatientSelected,
            ),
          ),
          const VerticalDivider(width: 1, thickness: 1),
          // Detail pane - visit / ถ่ายภาพ / ดูรูป
          Expanded(
            child: Navigator(
              key: _detailNavKey,
              onGenerateRoute: (_) => MaterialPageRoute(
                builder: (_) => const _DetailPlaceholder(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// แสดงตอนยังไม่ได้เลือกผู้ป่วยใน pane ขวา
class _DetailPlaceholder extends StatelessWidget {
  const _DetailPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.touch_app_outlined,
              size: 96,
              color: AppTheme.primaryBlue.withOpacity(0.4),
            ),
            const SizedBox(height: 16),
            const Text(
              'เลือกผู้ป่วยจากรายการด้านซ้าย',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'เพื่อดู Visit และเริ่มถ่ายภาพ',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
