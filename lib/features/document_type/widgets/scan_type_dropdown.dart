import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/scan_type_model.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/scan_type_provider.dart';

class ScanTypeDropdown extends StatelessWidget {
  final Function(ScanType) onSelected;

  const ScanTypeDropdown({
    super.key,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ScanTypeProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: LinearProgressIndicator(color: AppTheme.primaryBlue),
          );
        }

        if (provider.error != null) {
          return Row(
            children: [
              Icon(Icons.error, color: AppTheme.error, size: 20),
              const SizedBox(width: 8),
              const Text('Error loading types'),
              TextButton(
                onPressed: () => provider.reloadScanTypes(),
                child: const Text('Retry'),
              ),
            ],
          );
        }

        return DropdownButtonFormField<ScanType>(
          value: provider.selectedScanType,
          decoration: const InputDecoration(
            labelText: 'ประเภทเอกสาร',
            prefixIcon: Icon(Icons.category, color: AppTheme.primaryBlue),
          ),
          hint: const Text('เลือกประเภทเอกสาร'),
          items: provider.scanTypes.map((scanType) {
            return DropdownMenuItem<ScanType>(
              value: scanType,
              child: Text(scanType.name),
            );
          }).toList(),
          onChanged: (scanType) {
            if (scanType != null) {
              provider.selectScanType(scanType);
              onSelected(scanType);
            }
          },
          validator: (value) {
            if (value == null) {
              return 'กรุณาเลือกประเภทเอกสาร';
            }
            return null;
          },
        );
      },
    );
  }
}
