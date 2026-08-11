import '../entities/zikr_entity.dart';

/// **واجهة مستودع الأذكار والمسبحة (Azkar Repository Interface)**
abstract class AzkarRepository {
  /// جلب الأذكار حسب التصنيف (الصباح، المساء، النوم، إلخ)
  Future<List<ZikrEntity>> getAzkarByCategory(AzkarCategoryType category);

  /// تحديث عدد مرات قراءة ذكر معين
  Future<void> updateZikrProgress(String zikrId, int newCount);

  /// إعادة ضبط أذكار تصنيف معين للبدء من جديد
  Future<void> resetCategoryProgress(AzkarCategoryType category);

  /// جلب التسبيحات الحرة للمسبحة الإلكترونية
  Future<int> getFreeTasbeehCount();

  /// حفظ العداد الحر للمسبحة الإلكترونية
  Future<void> saveFreeTasbeehCount(int count);
}
