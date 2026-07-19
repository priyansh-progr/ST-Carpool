import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  // Ensure Flutter framework is fully initialized before Supabase
  WidgetsFlutterBinding.ensureInitialized();

  // Initializing Supabase with your project credentials
  await Supabase.initialize(
    url: "https://botfsyalzdpbxbyemasb.supabase.co",
    anonKey:
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJvdGZzeWFsemRwYnhieWVtYXNiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODEyNTMwNjgsImV4cCI6MjA5NjgyOTA2OH0.YU_raFLcvkygfZMqkQUqZdeVp_JFjsrtbdQ4LUl3su0",
  );

  runApp(const CarpoolApp());
}

class CarpoolApp extends StatelessWidget {
  const CarpoolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ST Carpool',
      home: SplashScreen(),
    );
  }
}
