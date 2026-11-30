// ============================================================================
// File: main.dart
// Project: Tasky - Simple Task & To-Do Management System
// Requirements Met:
//   - Storage: Hive & Hive Flutter (Local database with Boxes)
//   - State Management: Provider (ChangeNotifier, MultiProvider, Consumer)
//   - 4 CRUD Operations: Get, Add, Update, Delete for Categories & Tasks
//   - Features: Login, Register, Category Management, Task Management
//   - Screen Count: 3 Screens (AuthScreen, HomeScreen, CategoryScreen) + SplashScreen
//   - Strictly NO unauthorized packages (only hive, hive_flutter, provider)
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Services
import 'services/hive_service.dart';

// Providers
import 'providers/auth_provider.dart';
import 'providers/category_provider.dart';
import 'providers/task_provider.dart';

// Screens
import 'screens/splash_screen.dart';

// Main entry point of the application
void main() async {
  // 1. Ensure Flutter engine and widget bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Hive and open all local storage boxes
  await HiveService.init();

  // 3. Launch Flutter App wrapped inside MultiProvider
  runApp(
    MultiProvider(
      providers: [
        // AuthProvider: Handles login, register, and active user session
        ChangeNotifierProvider(create: (_) => AuthProvider()),

        // CategoryProvider: Handles Category CRUD operations with Hive
        ChangeNotifierProvider(create: (_) => CategoryProvider()),

        // TaskProvider: Handles Task CRUD operations, filters, and completion status
        ChangeNotifierProvider(create: (_) => TaskProvider()),
      ],
      child: const TaskyApp(),
    ),
  );
}

// Root Application Widget
class TaskyApp extends StatelessWidget {
  const TaskyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Application title
      title: 'Tasky',

      // Remove debug banner from top right corner
      debugShowCheckedModeBanner: false,

      // App Theme: Fresh Teal & Mint palette for Tasky
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFFF7FAF9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          primary: const Color(0xFF00796B), // Teal 700
          secondary: const Color(0xFF00BFA5), // Teal Accent
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
        ),
      ),

      // Initial landing screen: Animated SplashScreen
      home: const SplashScreen(),
    );
  }
}
