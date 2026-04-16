// lib/main.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:gestion_bancaire/views/admin_dashboard_screen.dart';
import 'package:gestion_bancaire/views/dashboard_screen.dart';
import 'package:gestion_bancaire/views/history_screen.dart';
import 'package:gestion_bancaire/views/login_screen.dart';
import 'package:gestion_bancaire/views/register_screen.dart';
import 'package:gestion_bancaire/views/transfer_screen.dart';
import 'package:provider/provider.dart';

// ViewModels
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/account_viewmodel.dart';

// Services
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialisation Firebase (solution simple)
  await Firebase.initializeApp();

  // ✅ Initialiser notifications
  await NotificationService().initialize();

  runApp(const BankingApp());
}

class BankingApp extends StatelessWidget {
  const BankingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => AccountViewModel()),
      ],
      child: MaterialApp(
        title: 'BankApp',
        debugShowCheckedModeBanner: false,

        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1A237E),
            primary: const Color(0xFF1A237E),
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),

        initialRoute: '/login',

        routes: {
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/dashboard': (_) => const DashboardScreen(),
          '/transfer': (_) => const TransferScreen(),
          '/history': (_) => const HistoryScreen(),
          '/admin': (_) => const AdminDashboardScreen(),
        },
      ),
    );
  }
}
