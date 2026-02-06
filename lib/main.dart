import 'package:barbearia_app/screens/auth/auth_check.dart';
import 'package:barbearia_app/screens/auth/login_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://cpdwpqnnaccfoduzkbim.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNwZHdwcW5uYWNjZm9kdXprYmltIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg3MzAwMTgsImV4cCI6MjA4NDMwNjAxOH0.hf-vSajxJdXkHfP6dFBbix2hDk-AUOsmzWVw4RUZ8wI',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Pegamos a sessão atual do Supabase
    final session = Supabase.instance.client.auth.currentSession;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        primaryColor: Colors.orange,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: Brightness.dark,
          primary: Colors.orange,
        ),
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1C1C1C),
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.orange,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1E1E1E),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ), // O erro estava aqui, removi o parêntese extra
      home: session == null ? const LoginPage() : const AuthCheck(),
      routes: {'/login': (context) => const LoginPage()},
    );
  }
}
