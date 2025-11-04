import 'package:flutter/material.dart';
import 'package:heathy_app/providers/app_provider.dart'; // Sửa 'frontend' thành 'heathy_app'
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/auth_gate.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, AppProvider>(
          create: (_) => AppProvider(null),
          update: (context, auth, previous) => AppProvider(
            auth.status == AuthStatus.authenticated ? "token_placeholder" : null,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Heathy App', // Đổi tên app
        theme: ThemeData(
          primarySwatch: Colors.teal,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF121212),
          cardColor: const Color(0xFF1E1E1E),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1E1E1E),
            elevation: 0,
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: Color(0xFF1E1E1E),
            selectedItemColor: Colors.tealAccent,
            unselectedItemColor: Colors.grey,
          ),
          colorScheme: ColorScheme.fromSwatch(
            primarySwatch: Colors.teal,
            brightness: Brightness.dark,
          ).copyWith(
            secondary: Colors.tealAccent,
          ),
        ),
        debugShowCheckedModeBanner: false,
        home: const AuthGate(),
      ),
    );
  }
}