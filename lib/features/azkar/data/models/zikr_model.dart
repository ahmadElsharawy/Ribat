import '../../domain/entities/zikr_entity.dart';

/// **نموذج بيانات الذكر (Zikr Model)**
class ZikrModel {
  final String id;
  final String content;
  final String? virtue;
  final int count;
  final int currentCount;
  final String categoryId;

  ZikrModel({
    required this.id,
    required this.content,
    this.virtue,
    required this.count,
    this.currentCount = 0,
    required this.categoryId,
  });

  factory ZikrModel.fromEntity(ZikrEntity entity) {
    return ZikrModel(
      id: entity.id,
      content: entity.content,
      virtue: entity.virtue,
      count: entity.count,
      currentCount: entity.currentCount,
      categoryId: entity.categoryId,
    );
  }

  ZikrEntity toEntity() {
    return ZikrEntity(
      id: id,
      content: content,
      virtue: virtue,
      count: count,
      currentCount: currentCount,
      categoryId: categoryId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'virtue': virtue,
      'count': count,
      'currentCount': currentCount,
      'categoryId': categoryId,
    };
  }

  factory ZikrModel.fromMap(Map<String, dynamic> map) {
    return ZikrModel(
      id: map['id'] ?? '',
      content: map['content'] ?? '',
      virtue: map['virtue'],
      count: map['count'] ?? 1,
      currentCount: map['currentCount'] ?? 0,
      categoryId: map['categoryId'] ?? '',
    );
  }
}
