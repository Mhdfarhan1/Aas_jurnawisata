import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/trip_provider.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TripProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Jurnal Wisata',
        theme: ThemeData(
          primarySwatch: Colors.blue, // Sesuaikan warna kesukaan
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}