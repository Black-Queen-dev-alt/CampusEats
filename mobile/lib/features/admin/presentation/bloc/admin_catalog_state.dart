import 'package:equatable/equatable.dart';
import 'package:campus_eats_mobile/core/errors/failure.dart';
import 'package:campus_eats_mobile/features/menu/domain/dish.dart';
import 'package:campus_eats_mobile/features/time_slots/domain/time_slot.dart';

abstract class AdminCatalogState extends Equatable {
  const AdminCatalogState();

  @override
  List<Object?> get props => const [];
}

class AdminCatalogLoading extends AdminCatalogState {
  const AdminCatalogLoading();
}

class AdminCatalogLoaded extends AdminCatalogState {
  const AdminCatalogLoaded({required this.dishes, required this.slots});

  final List<Dish> dishes;
  final List<TimeSlot> slots;

  @override
  List<Object?> get props => [dishes, slots];
}

class AdminCatalogEmpty extends AdminCatalogState {
  const AdminCatalogEmpty();
}

class AdminCatalogFailure extends AdminCatalogState {
  const AdminCatalogFailure(this.failure);
  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
