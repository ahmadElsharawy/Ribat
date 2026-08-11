import 'package:equatable/equatable.dart';

/// **تصنيفات الأذكار المتاحة**
enum AzkarCategoryType {
  morning('أذكار الصباح', 'sun', 'تزود بها في مطلع يومك'),
  evening('أذكار المساء', 'moon', 'حصن بها نفسك في مسائك'),
  afterPrayer('أذكار بعد الصلاة', 'mosque', 'الأذكار المأثورة دبر كل صلاة'),
  sleeping('أذكار النوم', 'bed', 'حصنك قبل المنام'),
  tasbeeh('المسبحة الإلكترونية', 'counter', 'عداد التسبيح الحر والمطلق');

  final String title;
  final String iconName;
  final String description;
  const AzkarCategoryType(this.title, this.iconName, this.description);
}

/// **كيان الذكر الواحد (Zikr Entity)**
class ZikrEntity extends Equatable {
  final String id;
  final String content;
  final String? virtue; // الفضل أو البركة المترتبة على الذكر
  final int count; // العدد المطلوب للذكر (مثلاً 3 أو 33 أو 100)
  final int currentCount; // العدد الحالي الذي أتمه المستخدم
  final String categoryId;

  const ZikrEntity({
    required this.id,
    required this.content,
    this.virtue,
    required this.count,
    this.currentCount = 0,
    required this.categoryId,
  });

  bool get isCompleted => currentCount >= count;
  int get remainingCount => (count - currentCount).clamp(0, count);

  ZikrEntity copyWith({
    String? id,
    String? content,
    String? virtue,
    int? count,
    int? currentCount,
    String? categoryId,
  }) {
    return ZikrEntity(
      id: id ?? this.id,
      content: content ?? this.content,
      virtue: virtue ?? this.virtue,
      count: count ?? this.count,
      currentCount: currentCount ?? this.currentCount,
      categoryId: categoryId ?? this.categoryId,
    );
  }

  @override
  List<Object?> get props => [id, content, virtue, count, currentCount, categoryId];
}
