import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'pages/pu_profile.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Profile App',

      // ❌ เอา dark theme ออก
      // theme: ThemeData.dark(),

      // ✅ ใช้ theme ปกติ (พื้นหลังขาว)
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF6F6F6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF59A78C),
          foregroundColor: Colors.white,
        ),
      ),

      // ✅ ตัวนี้คือหัวใจที่ทำให้ "ตัวหนังสือใหญ่ขึ้นจริง"
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaleFactor: mediaQuery.textScaleFactor * 1.2,
          ),
          child: child!,
        );
      },

      home: const ProfilePage(),

      // 🔹 localization
      locale: const Locale('th', 'TH'),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [
        Locale('th', 'TH'),
        Locale('en', 'US'),
      ],
    );
  }
}
