import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/fuel_provider.dart';
import 'screens/home_screen.dart';
import 'screens/pending_entry_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FuelProvider()),
      ],
      child: const Miapp(),
    ),
  );
}

class Miapp extends StatelessWidget {
  const Miapp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jugaadu Mileage Tracker',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.black,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Colors.orangeAccent, // Neon Orange
          secondary: Colors.greenAccent, // Neon Green
          surface: Color(0xFF1E1E1E),
        ),
        fontFamily: 'Roboto', // Default usually fine, assume Automotivish look via sizes
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/pending': (context) => const PendingEntryScreen(),
      },
    );
  }
}
