import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:campus_eats_mobile/core/errors/error_mapper.dart';
import 'package:campus_eats_mobile/core/errors/failure.dart';
import 'package:campus_eats_mobile/features/kitchen/data/kitchen_remote_data_source.dart';
import 'package:campus_eats_mobile/features/kitchen/presentation/bloc/kitchen_orders_event.dart';
import 'package:campus_eats_mobile/features/kitchen/presentation/bloc/kitchen_orders_state.dart';

class KitchenOrdersBloc extends Bloc<KitchenOrdersEvent, KitchenOrdersState> {
  KitchenOrdersBloc(this.remote) : super(const KitchenOrdersLoading()) {
    on<KitchenSlotChanged>(_onSlotChanged);
    on<KitchenOrdersRequested>(_onRequested);
    on<KitchenStatusFilterChanged>(_onFilterChanged);
    on<KitchenStatusChangeRequested>(_onStatusChange, transformer: droppable());
  }

  final KitchenRemoteDataSource remote;
  String? slotId;
  String? statusFilter;

  Future<void> _onSlotChanged(
    KitchenSlotChanged event,
    Emitter<KitchenOrdersState> emit,
  ) async {
    slotId = event.slotId;
    add(const KitchenOrdersRequested());
  }

  Future<void> _onFilterChanged(
    KitchenStatusFilterChanged event,
    Emitter<KitchenOrdersState> emit,
  ) async {
    statusFilter = event.status;
    add(const KitchenOrdersRequested());
  }

  Future<void> _onRequested(
    KitchenOrdersRequested event,
    Emitter<KitchenOrdersState> emit,
  ) async {
    if (slotId == null || slotId!.isEmpty) {
      emit(const KitchenOrdersEmpty());
      return;
    }
    emit(const KitchenOrdersLoading());
    try {
      final result = await remote.getSlotOrders(
        slotId: slotId!,
        status: statusFilter,
      );
      final orders = result.items.map((dto) => dto.toDomain()).toList();
      if (orders.isEmpty) {
        emit(KitchenOrdersEmpty(statusFilter: statusFilter));
      } else {
        emit(KitchenOrdersLoaded(orders: orders, statusFilter: statusFilter));
      }
    } on DioException catch (error) {
      emit(KitchenOrdersFailure(mapDioError(error)));
    } on FormatException {
      emit(const KitchenOrdersFailure(ServerFailure('Réponse API invalide')));
    }
  }

  Future<void> _onStatusChange(
    KitchenStatusChangeRequested event,
    Emitter<KitchenOrdersState> emit,
  ) async {
    final current = state;
    try {
      final dto = await remote.changeStatus(event.orderId, event.nextStatus);
      if (current is KitchenOrdersLoaded) {
        final updated = dto.toDomain();
        emit(
          KitchenOrdersLoaded(
            orders: current.orders
                .map((order) => order.id == updated.id ? updated : order)
                .toList(),
            statusFilter: statusFilter,
          ),
        );
      } else {
        add(const KitchenOrdersRequested());
      }
    } on DioException catch (error) {
      emit(KitchenOrdersFailure(mapDioError(error)));
    } on FormatException {
      emit(const KitchenOrdersFailure(ServerFailure('Réponse API invalide')));
    }
  }
}
