import 'package:equatable/equatable.dart';

abstract class KitchenOrdersEvent extends Equatable {
  const KitchenOrdersEvent();

  @override
  List<Object?> get props => const [];
}

class KitchenSlotChanged extends KitchenOrdersEvent {
  const KitchenSlotChanged(this.slotId);
  final String? slotId;

  @override
  List<Object?> get props => [slotId];
}

class KitchenOrdersRequested extends KitchenOrdersEvent {
  const KitchenOrdersRequested();
}

class KitchenStatusFilterChanged extends KitchenOrdersEvent {
  const KitchenStatusFilterChanged(this.status);
  final String? status;

  @override
  List<Object?> get props => [status];
}

class KitchenStatusChangeRequested extends KitchenOrdersEvent {
  const KitchenStatusChangeRequested(this.orderId, this.nextStatus);
  final String orderId;
  final String nextStatus;

  @override
  List<Object?> get props => [orderId, nextStatus];
}
