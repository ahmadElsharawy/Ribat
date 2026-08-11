import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/zikr_entity.dart';
import '../../domain/repositories/azkar_repository.dart';
import 'azkar_state.dart';

/// **مُدير حالة الأذكار والمسبحة الإلكترونية (Azkar & Masbaha Cubit)**
class AzkarCubit extends Cubit<AzkarState> {
  final AzkarRepository repository;

  AzkarCubit({required this.repository}) : super(AzkarInitial());

  /// تحميل الأذكار لتصنيف معين
  Future<void> loadCategoryAzkar(AzkarCategoryType category) async {
    try {
      emit(AzkarLoading());
      final azkarList = await repository.getAzkarByCategory(category);
      _emitCategoryState(category, azkarList);
    } catch (e) {
      emit(AzkarError('تعذر تحميل الأذكار: ${e.toString()}'));
    }
  }

  /// زيادة عدد قراءة ذكر معين عند الضغط عليه
  Future<void> incrementZikrCount(ZikrEntity zikr) async {
    if (state is AzkarLoaded) {
      final currentState = state as AzkarLoaded;

      if (zikr.isCompleted) return; // تم الختام لهذا الذكر

      // تشغيل اهتزاز لمسي خفيف لراحة المستخدم وتأكيد الضغط
      HapticFeedback.lightImpact();

      final newCount = zikr.currentCount + 1;
      await repository.updateZikrProgress(zikr.id, newCount);

      final updatedList = currentState.azkarList.map((item) {
        if (item.id == zikr.id) {
          return item.copyWith(currentCount: newCount);
        }
        return item;
      }).toList();

      // اهتزاز أقوى قليلاً عند ختم الذكر بالكامل
      if (newCount >= zikr.count) {
        HapticFeedback.mediumImpact();
      }

      _emitCategoryState(currentState.category, updatedList);
    }
  }

  /// إعادة ضبط أذكار التبويب بالكامل للبدء مجدداً
  Future<void> resetCategory(AzkarCategoryType category) async {
    try {
      await repository.resetCategoryProgress(category);
      await loadCategoryAzkar(category);
    } catch (e) {
      emit(AzkarError('تعذر إعادة ضبط التقدّم'));
    }
  }

  /// --- وظائف المسبحة الإلكترونية الحرة ---

  /// تحميل العداد الحر للمسبحة
  Future<void> loadFreeTasbeeh({String initialZikr = 'سُبْحَانَ اللَّهِ'}) async {
    try {
      final count = await repository.getFreeTasbeehCount();
      emit(FreeTasbeehLoaded(counter: count, activeZikr: initialZikr));
    } catch (e) {
      emit(FreeTasbeehLoaded(counter: 0, activeZikr: initialZikr));
    }
  }

  /// النقر المباشر في المسبحة الإلكترونية
  Future<void> incrementFreeTasbeeh() async {
    if (state is FreeTasbeehLoaded) {
      final currentState = state as FreeTasbeehLoaded;
      HapticFeedback.selectionClick();

      final newCounter = currentState.counter + 1;
      await repository.saveFreeTasbeehCount(newCounter);

      emit(FreeTasbeehLoaded(
        counter: newCounter,
        activeZikr: currentState.activeZikr,
      ));
    }
  }

  /// تغيير الذكر النشط في المسبحة
  void changeFreeTasbeehZikr(String newZikr) {
    if (state is FreeTasbeehLoaded) {
      final currentState = state as FreeTasbeehLoaded;
      emit(FreeTasbeehLoaded(
        counter: currentState.counter,
        activeZikr: newZikr,
      ));
    }
  }

  /// تصفير المسبحة الحرة
  Future<void> resetFreeTasbeeh() async {
    if (state is FreeTasbeehLoaded) {
      final currentState = state as FreeTasbeehLoaded;
      HapticFeedback.heavyImpact();
      await repository.saveFreeTasbeehCount(0);
      emit(FreeTasbeehLoaded(
        counter: 0,
        activeZikr: currentState.activeZikr,
      ));
    }
  }

  void _emitCategoryState(AzkarCategoryType category, List<ZikrEntity> list) {
    int totalRequired = 0;
    int totalCompleted = 0;

    for (final z in list) {
      totalRequired += z.count;
      totalCompleted += z.currentCount;
    }

    final double percentage = totalRequired > 0 ? (totalCompleted / totalRequired).clamp(0.0, 1.0) : 0.0;
    final bool isCompleted = totalCompleted >= totalRequired && totalRequired > 0;

    emit(AzkarLoaded(
      category: category,
      azkarList: list,
      completionPercentage: percentage,
      isCategoryCompleted: isCompleted,
    ));
  }
}
