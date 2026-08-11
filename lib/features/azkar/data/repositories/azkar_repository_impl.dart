import '../../domain/entities/zikr_entity.dart';
import '../../domain/repositories/azkar_repository.dart';
import '../datasources/azkar_local_datasource.dart';

/// **تطبيق مستودع الأذكار والمسبحة (Azkar Repository Implementation)**
class AzkarRepositoryImpl implements AzkarRepository {
  final AzkarLocalDataSource localDataSource;

  AzkarRepositoryImpl({required this.localDataSource});

  @override
  Future<List<ZikrEntity>> getAzkarByCategory(AzkarCategoryType category) async {
    return await localDataSource.getAzkarByCategory(category);
  }

  @override
  Future<void> updateZikrProgress(String zikrId, int newCount) async {
    await localDataSource.updateZikrProgress(zikrId, newCount);
  }

  @override
  Future<void> resetCategoryProgress(AzkarCategoryType category) async {
    await localDataSource.resetCategoryProgress(category);
  }

  @override
  Future<int> getFreeTasbeehCount() async {
    return await localDataSource.getFreeTasbeehCount();
  }

  @override
  Future<void> saveFreeTasbeehCount(int count) async {
    await localDataSource.saveFreeTasbeehCount(count);
  }
}
