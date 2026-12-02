
import 'package:flutter/material.dart';

// IMPORT HALAMAN
import 'package:kalkulator_zakat/screen/kalkulator_zakat_screen.dart';
import 'package:kalkulator_zakat/screen/kalkulator_penghasilan_screen.dart';
import 'package:kalkulator_zakat/screen/zakat_emas_screen.dart';
import 'package:kalkulator_zakat/screen/zakat_perak_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Kalkulator Zakat',

      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B8063),
          primary: const Color(0xFF1B8063),
          surface: const Color(0xFFF7F8F2),
        ),

        scaffoldBackgroundColor: const Color(0xFFF7F8F2),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1B8063),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
      ),

      // HALAMAN AWAL
      home: const KalkulatorZakatScreen(),
    );
  }
}
