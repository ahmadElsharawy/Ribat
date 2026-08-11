import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';

/// **نقطة الانطلاق الرئيسية لتطبيق رِبَاط (main.dart)**
/// يتم هنا تهيئة محركات الإطار والتخزين المحلي Hive قبل إطلاق التطبيق.
void main() async {
  // 1. ضمان تهيئة Flutter Bindings بشكل صحيح قبل استدعاء أيكود Asynchronous
  WidgetsFlutterBinding.ensureInitialized();

  // 2. تهيئة محرك التخزين المحلي Hive للعمل بدون إنترنت (Offline-First)
  await Hive.initFlutter();

  // 3. تشغيل تطبيق رِبَاط
  runApp(const RibatApp());
}
