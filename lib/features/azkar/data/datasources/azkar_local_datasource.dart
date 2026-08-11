import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/zikr_entity.dart';
import '../models/zikr_model.dart';

/// **مصدر الأذكار المحلي وقاعدة البيانات المحلية المأثورة**
class AzkarLocalDataSource {
  static const String _azkarProgressBoxKey = 'azkar_progress_box';
  static const String _freeTasbeehKey = 'free_tasbeeh_count';

  /// الأذكار المأثورة والثابتة بالحدث والتصنيف
  static final Map<AzkarCategoryType, List<ZikrModel>> _initialAzkarData = {
    AzkarCategoryType.morning: [
      ZikrModel(
        id: 'm_1',
        content: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
        virtue: 'حفظ للمسلم في يومه من الشرور',
        count: 1,
        categoryId: 'morning',
      ),
      ZikrModel(
        id: 'm_2',
        content: 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ.',
        virtue: 'شكر لله على النعم والتسليم للقضاء',
        count: 1,
        categoryId: 'morning',
      ),
      ZikrModel(
        id: 'm_3',
        content: 'سَيِّدُ الاِسْتِغْفَارِ: اللَّهُمَّ أَنْتَ رَبِّي لاَ إِلَهَ إِلاَّ أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لاَ يَغْفِرُ الذُّنُوبَ إِلاَّ أَنْتَ.',
        virtue: 'من قالها موقناً بها ومات دخل الجنة',
        count: 1,
        categoryId: 'morning',
      ),
      ZikrModel(
        id: 'm_4',
        content: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ: عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ.',
        virtue: 'عدل أجر أذكار مضاعفة',
        count: 3,
        categoryId: 'morning',
      ),
      ZikrModel(
        id: 'm_5',
        content: 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لاَ إِلَهَ إِلاَّ أَنْتَ.',
        virtue: 'دعاء الصلاح والعافية والتسليم',
        count: 3,
        categoryId: 'morning',
      ),
      ZikrModel(
        id: 'm_6',
        content: 'بِسْمِ اللَّهِ الَّذِي لاَ يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الأَرْضِ وَلاَ فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
        virtue: 'لم يضره شيء في يومه',
        count: 3,
        categoryId: 'morning',
      ),
      ZikrModel(
        id: 'm_7',
        content: 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلاَ تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ.',
        virtue: 'دعاء الكرب وطلب الاستعانة بفضل الله',
        count: 1,
        categoryId: 'morning',
      ),
    ],
    AzkarCategoryType.evening: [
      ZikrModel(
        id: 'e_1',
        content: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ.',
        virtue: 'حراسة وحفظ للمسلم في ليلته',
        count: 1,
        categoryId: 'evening',
      ),
      ZikrModel(
        id: 'e_2',
        content: 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ وَإِلَيْكَ الْمَصِيرُ.',
        virtue: 'تجديد الإيمان والتوكل على الله',
        count: 1,
        categoryId: 'evening',
      ),
      ZikrModel(
        id: 'e_3',
        content: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',
        virtue: 'لم تضره حمة أو سوء في تلك الليلة',
        count: 3,
        categoryId: 'evening',
      ),
      ZikrModel(
        id: 'e_4',
        content: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالآخِرَةِ، اللَّهُمَّ اسْتُرْ عَوْرَاتِي وَآمِنْ رَوْعَاتِي.',
        virtue: 'دعاء الحفظ والستر في الدين والدنيا والاهل',
        count: 1,
        categoryId: 'evening',
      ),
    ],
    AzkarCategoryType.afterPrayer: [
      ZikrModel(
        id: 'p_1',
        content: 'أَسْتَغْفِرُ اللَّهَ (ثَلاَثاً)، اللَّهُمَّ أَنْتَ السَّلاَمُ وَمِنْكَ السَّلاَمُ، تَبَارَكْتَ يَا ذَا الْجَلاَلِ وَالإِكْرَامِ.',
        virtue: 'سنة مأثورة بعد كل صلاة مكتوبة',
        count: 1,
        categoryId: 'afterPrayer',
      ),
      ZikrModel(
        id: 'p_2',
        content: 'سُبْحَانَ اللَّهِ.',
        virtue: 'التسبيح دبر الصلاة',
        count: 33,
        categoryId: 'afterPrayer',
      ),
      ZikrModel(
        id: 'p_3',
        content: 'الْحَمْدُ لِلَّهِ.',
        virtue: 'التحميد دبر الصلاة',
        count: 33,
        categoryId: 'afterPrayer',
      ),
      ZikrModel(
        id: 'p_4',
        content: 'اللَّهُ أَكْبَرُ.',
        virtue: 'التكبير دبر الصلاة',
        count: 33,
        categoryId: 'afterPrayer',
      ),
      ZikrModel(
        id: 'p_5',
        content: 'لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
        virtue: 'غُفرت خطاياه وإن كانت مثل زبد البحر',
        count: 1,
        categoryId: 'afterPrayer',
      ),
    ],
    AzkarCategoryType.sleeping: [
      ZikrModel(
        id: 's_1',
        content: 'بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ.',
        virtue: 'سكينة وطمأنينة قبل المنام',
        count: 1,
        categoryId: 'sleeping',
      ),
      ZikrModel(
        id: 's_2',
        content: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.',
        virtue: 'تقال ثلاثاً عند وضع اليد تحت الخد الأيمن',
        count: 3,
        categoryId: 'sleeping',
      ),
      ZikrModel(
        id: 's_3',
        content: 'آيَةُ الْكُرْسِيِّ: {اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ الْحَيُّ الْقَيُّومُ...}',
        virtue: 'لا يزال عليك من الله حافظ ولا يقربك شيطان حتى تصبح',
        count: 1,
        categoryId: 'sleeping',
      ),
    ],
  };

  /// جلب قائمة أذكار تصنيف مع إرجاع التقدّم المخزن في Hive
  Future<List<ZikrEntity>> getAzkarByCategory(AzkarCategoryType category) async {
    final box = await Hive.openBox(_azkarProgressBoxKey);
    final initialList = _initialAzkarData[category] ?? [];

    return initialList.map((model) {
      final savedProgressKey = 'progress_${model.id}';
      final int savedCount = box.get(savedProgressKey, defaultValue: 0);

      return model.toEntity().copyWith(currentCount: savedCount);
    }).toList();
  }

  /// تحديث أعداد القراءة المخزنة محلياً
  Future<void> updateZikrProgress(String zikrId, int newCount) async {
    final box = await Hive.openBox(_azkarProgressBoxKey);
    await box.put('progress_$zikrId', newCount);
  }

  /// تصفير تقدّم تصنيف كامل للبدء مجدداً في اليوم التالي
  Future<void> resetCategoryProgress(AzkarCategoryType category) async {
    final box = await Hive.openBox(_azkarProgressBoxKey);
    final initialList = _initialAzkarData[category] ?? [];

    for (final zikr in initialList) {
      await box.put('progress_${zikr.id}', 0);
    }
  }

  /// جلب عداد المسبحة الإلكترونية الحر
  Future<int> getFreeTasbeehCount() async {
    final box = await Hive.openBox(_azkarProgressBoxKey);
    return box.get(_freeTasbeehKey, defaultValue: 0);
  }

  /// حفظ عداد المسبحة الإلكترونية الحر
  Future<void> saveFreeTasbeehCount(int count) async {
    final box = await Hive.openBox(_azkarProgressBoxKey);
    await box.put(_freeTasbeehKey, count);
  }
}
