import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/scan_type_model.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/scan_type_provider.dart';

class ScanTypeSelector extends StatelessWidget {
  final Function(ScanType) onSelected;

  const ScanTypeSelector({
    super.key,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ScanTypeProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(color: AppTheme.primaryBlue),
            ),
          );
        }

        if (provider.error != null) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(Icons.error_outline, color: AppTheme.error, size: 32),
                const SizedBox(height: 8),
                Text(
                  'ไม่สามารถโหลดประเภทเอกสารได้',
                  style: TextStyle(color: AppTheme.error),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => provider.reloadScanTypes(),
                  child: const Text('ลองใหม่'),
                ),
              ],
            ),
          );
        }

        if (provider.scanTypes.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'ไม่พบประเภทเอกสาร',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'เลือกประเภทเอกสาร',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: provider.scanTypes.map((scanType) {
                final isSelected = provider.selectedScanType?.id == scanType.id;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(scanType.name),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        provider.selectScanType(scanType);
                        onSelected(scanType);
                      }
                    },
                    selectedColor: AppTheme.primaryBlue,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: isSelected ? AppTheme.primaryBlue : Colors.grey.shade300,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}
