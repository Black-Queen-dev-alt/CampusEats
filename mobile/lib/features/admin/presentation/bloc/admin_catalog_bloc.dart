import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:campus_eats_mobile/core/errors/error_mapper.dart';
import 'package:campus_eats_mobile/core/errors/failure.dart';
import 'package:campus_eats_mobile/features/admin/data/admin_remote_data_source.dart';

import 'admin_catalog_event.dart';
import 'admin_catalog_state.dart';

class AdminCatalogBloc extends Bloc<AdminCatalogEvent, AdminCatalogState> {
  AdminCatalogBloc(this.remote) : super(const AdminCatalogLoading()) {
    on<AdminCatalogRequested>(_onRequested);
    on<DishCreated>(_onDishCreated, transformer: droppable());
    on<DishUpdated>(_onDishUpdated, transformer: droppable());
    on<SlotCreated>(_onSlotCreated, transformer: droppable());
    on<SlotUpdated>(_onSlotUpdated, transformer: droppable());
    on<MenuSaved>(_onMenuSaved, transformer: droppable());
  }

  final AdminRemoteDataSource remote;
  String _date = '';

  Future<void> _onRequested(
    AdminCatalogRequested event,
    Emitter<AdminCatalogState> emit,
  ) async {
    _date = event.date;
    emit(const AdminCatalogLoading());
    try {
      final dishes = await remote.getDishes();
      final slots = await remote.getSlots(event.date);
      final menuDto = await remote.getMenu(event.date);
      final dishDomains = dishes.map((dto) => dto.toDomain()).toList();
      final slotDomains = slots.map((dto) => dto.toDomain()).toList();
      if (dishDomains.isEmpty && slotDomains.isEmpty && menuDto == null) {
        emit(const AdminCatalogEmpty());
      } else {
        emit(
          AdminCatalogLoaded(
            dishes: dishDomains,
            slots: slotDomains,
            menu: menuDto?.toDomain(),
            menuIsPublished: menuDto?.isPublished ?? true,
          ),
        );
      }
    } on DioException catch (error) {
      emit(AdminCatalogFailure(mapDioError(error)));
    } on FormatException {
      emit(const AdminCatalogFailure(ServerFailure('Réponse API invalide')));
    }
  }

  Future<void> _onDishCreated(
    DishCreated event,
    Emitter<AdminCatalogState> emit,
  ) async {
    await _saving(
      () => remote.createDish(event.data, image: event.image),
      emit,
    );
  }

  Future<void> _onDishUpdated(
    DishUpdated event,
    Emitter<AdminCatalogState> emit,
  ) async {
    await _saving(
      () => remote.updateDish(event.id, event.data, image: event.image),
      emit,
    );
  }

  Future<void> _onSlotCreated(
    SlotCreated event,
    Emitter<AdminCatalogState> emit,
  ) async {
    await _saving(() => remote.createSlot(event.data), emit);
  }

  Future<void> _onSlotUpdated(
    SlotUpdated event,
    Emitter<AdminCatalogState> emit,
  ) async {
    await _saving(() => remote.updateSlot(event.id, event.data), emit);
  }

  Future<void> _onMenuSaved(
    MenuSaved event,
    Emitter<AdminCatalogState> emit,
  ) async {
    final published = event.data['isPublished'] == true;
    await _saving(
      () => event.id == null
          ? remote.createMenu(event.data)
          : remote.updateMenu(event.id!, event.data),
      emit,
      successMessage: event.id == null
          ? published
                ? 'Menu enregistré et publié avec succès.'
                : 'Menu enregistré comme brouillon.'
          : published
          ? 'Menu mis à jour et publié.'
          : 'Menu mis à jour comme brouillon.',
    );
  }

  Future<void> _saving(
    Future<Object> Function() operation,
    Emitter<AdminCatalogState> emit, {
    String? successMessage,
  }) async {
    try {
      await operation();
      if (successMessage != null) {
        emit(AdminCatalogSuccess(successMessage));
      }
      if (_date.isNotEmpty) add(AdminCatalogRequested(_date));
    } on DioException catch (error) {
      emit(AdminCatalogFailure(mapDioError(error)));
    } on FormatException {
      emit(const AdminCatalogFailure(ServerFailure('Réponse API invalide')));
    }
  }
}
