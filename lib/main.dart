import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state_management/journal_provider.dart';
import 'screens/search_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => JournalProvider())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Journal Trend Analyzer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // 1. Kích hoạt Material 3 và sử dụng ColorScheme từ seed color
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),

        // 2. Cấu hình AppBarTheme theo chuẩn M3
        appBarTheme: const AppBarTheme(
          scrolledUnderElevation: 0, // Loại bỏ bóng đổ khi cuộn
          centerTitle: false, // Căn lề trái cho tiêu đề trên Android
        ),

        // 3. Cấu hình CardTheme theo chuẩn M3
        cardTheme: CardThemeData(
          elevation: 0, // Sử dụng màu sắc thay vì bóng đổ
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),

        // 4. Cấu hình ChipTheme theo chuẩn M3
        chipTheme: const ChipThemeData(
          shape: StadiumBorder(), // Hình dạng viên thuốc (pill-shape)
        ),
      ),
      home: const SearchScreen(),
    );
  }
}
