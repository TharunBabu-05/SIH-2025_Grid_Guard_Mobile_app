import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'providers/auth_provider.dart';
import 'providers/phase_data_provider.dart';
import 'screens/login_screen.dart';
import 'config/app_config.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive storage
  await StorageService.init();
  
  // Initialize Firebase only if configured
  bool firebaseInitialized = false;
  try {
    await Firebase.initializeApp();
    firebaseInitialized = true;
  } catch (e) {
    // Firebase not configured - app will work in development mode
    debugPrint('Firebase initialization failed: $e');
    debugPrint('Running in development mode without Firebase');
  }
  
  runApp(MyApp(firebaseInitialized: firebaseInitialized));
}

class MyApp extends StatelessWidget {
  final bool firebaseInitialized;
  
  const MyApp({super.key, required this.firebaseInitialized});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PhaseDataProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: AppColors.background,
          primaryColor: AppColors.primaryBlue,
          colorScheme: ColorScheme.dark(
            primary: AppColors.primaryBlue,
            secondary: AppColors.primaryBlue,
            surface: AppColors.cardBackground,
          ),
          cardTheme: CardThemeData(
            color: AppColors.cardBackground,
            elevation: AppDimensions.cardElevation,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            ),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.cardBackground,
            elevation: 0,
          ),
          textTheme: const TextTheme(
            displayLarge: AppTextStyles.heading,
            displayMedium: AppTextStyles.subheading,
            bodyLarge: AppTextStyles.body,
            bodyMedium: AppTextStyles.label,
            titleLarge: AppTextStyles.value,
          ),
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // For now, go directly to login screen
        // Later you can check authProvider.isAuthenticated
        return const LoginScreen();
      },
    );
  }
}

