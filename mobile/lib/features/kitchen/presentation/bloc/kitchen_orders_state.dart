import 'package:equatable/equatable.dart';
import 'package:campus_eats_mobile/core/errors/failure.dart';
import 'package:campus_eats_mobile/features/orders/domain/order.dart';

abstract class KitchenOrdersState extends Equatable {
  const KitchenOrdersState();

  @override
  List<Object?> get props => const [];
}

class KitchenOrdersLoading extends KitchenOrdersState {
  const KitchenOrdersLoading();
}

class KitchenOrdersLoaded extends KitchenOrdersState {
  const KitchenOrdersLoaded({required this.orders, this.statusFilter});

  final List<Order> orders;
  final String? statusFilter;

  @override
  List<Object?> get props => [orders, statusFilter];
}

class KitchenOrdersEmpty extends KitchenOrdersState {
  const KitchenOrdersEmpty({this.statusFilter});
  final String? statusFilter;

  @override
  List<Object?> get props => [statusFilter];
}

class KitchenOrdersFailure extends KitchenOrdersState {
  const KitchenOrdersFailure(this.failure);
  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
