import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'features/splash_permission/presentation/screens/location_permission_screen.dart';

/// **تطبيق رِبَاط الأساسي (RibatApp)**
/// يبدأ مباشرة ببوابة صلاحيات الموقع الإجبارية قبل الدخول للشاشات.
class RibatApp extends StatelessWidget {
  const RibatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'رِبَاط',
      debugShowCheckedModeBanner: false,

      // --- إعدادات اللغة العربية والاتجاه RTL ---
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [
        Locale('ar', 'SA'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // --- إعدادات الثيمات (فاتح / داكن) ---
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      // --- بداية التطبيق ببوابة طلب صلاحية الموقع الإجبارية ---
      home: const LocationPermissionGateScreen(),
    );
  }
}
