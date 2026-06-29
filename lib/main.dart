import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/api_constants.dart';
import 'features/patient_search/providers/patient_provider.dart';
import 'features/visit_selection/providers/visit_provider.dart';
import 'features/document_type/providers/scan_type_provider.dart';
import 'features/image_preview/providers/image_provider.dart';
import 'features/settings/providers/connection_provider.dart';
import 'features/home/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Create connection provider and load settings
  final connectionProvider = ConnectionProvider();
  await connectionProvider.loadSettings();

  // Set the base URL and BMS session (staff + officerId) from settings
  ApiConstants.setBaseUrl(connectionProvider.baseUrl);
  ApiConstants.setStaff(connectionProvider.staff);
  ApiConstants.setOfficerId(connectionProvider.officerId);

  runApp(BMSPhotoApp(connectionProvider: connectionProvider));
}

class BMSPhotoApp extends StatelessWidget {
  final ConnectionProvider connectionProvider;

  const BMSPhotoApp({super.key, required this.connectionProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: connectionProvider),
        ChangeNotifierProvider(create: (_) => PatientProvider()),
        ChangeNotifierProvider(create: (_) => VisitProvider()),
        ChangeNotifierProvider(create: (_) => ScanTypeProvider()),
        ChangeNotifierProvider(create: (_) => PatientImageProvider()),
      ],
      child: MaterialApp(
        title: 'BMS Photo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
