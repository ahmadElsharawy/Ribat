import 'package:equatable/equatable.dart';
import '../../domain/entities/zikr_entity.dart';

abstract class AzkarState extends Equatable {
  const AzkarState();

  @override
  List<Object?> get props => [];
}

class AzkarInitial extends AzkarState {}

class AzkarLoading extends AzkarState {}

class AzkarLoaded extends AzkarState {
  final AzkarCategoryType category;
  final List<ZikrEntity> azkarList;
  final double completionPercentage;
  final bool isCategoryCompleted;

  const AzkarLoaded({
    required this.category,
    required this.azkarList,
    required this.completionPercentage,
    required this.isCategoryCompleted,
  });

  @override
  List<Object?> get props => [
        category,
        azkarList,
        completionPercentage,
        isCategoryCompleted,
      ];
}

class FreeTasbeehLoaded extends AzkarState {
  final int counter;
  final String activeZikr;

  const FreeTasbeehLoaded({
    required this.counter,
    required this.activeZikr,
  });

  @override
  List<Object?> get props => [counter, activeZikr];
}

class AzkarError extends AzkarState {
  final String message;

  const AzkarError(this.message);

  @override
  List<Object?> get props => [message];
}
