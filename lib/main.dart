import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/patient_search/providers/patient_provider.dart';
import 'features/visit_selection/providers/visit_provider.dart';
import 'features/document_type/providers/scan_type_provider.dart';
import 'features/image_preview/providers/image_provider.dart';
import 'features/patient_search/screens/patient_search_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BMSPhotoApp());
}

class BMSPhotoApp extends StatelessWidget {
  const BMSPhotoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PatientProvider()),
        ChangeNotifierProvider(create: (_) => VisitProvider()),
        ChangeNotifierProvider(create: (_) => ScanTypeProvider()),
        ChangeNotifierProvider(create: (_) => PatientImageProvider()),
      ],
      child: MaterialApp(
        title: 'BMS Photo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const PatientSearchScreen(),
      ),
    );
  }
}
