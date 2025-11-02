import 'package:flutter/material.dart';
import 'package:product/screens/product_screen.dart';

// Fungsi utama yang pertama kali dijalankan saat aplikasi dibuka
void main() {
  runApp(const MyApp());
}

// Widget utama aplikasi Flutter
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Produk Online',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFDC1B4)),

        // Warna latar belakang untuk seluruh halaman
        scaffoldBackgroundColor: const Color(0xFFFFF8F6),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFDC1B4),
          foregroundColor: Colors.black,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.black87,
          ),
        ),

        useMaterial3: true,
      ),

      // Menentukan halaman pertama yang akan ditampilkan saat aplikasi dibuka
      home: const ProductGridScreen(),
    );
  }
}
