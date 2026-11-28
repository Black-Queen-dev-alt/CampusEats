import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:campus_eats_mobile/core/errors/error_mapper.dart';
import 'package:campus_eats_mobile/core/errors/failure.dart';
import 'package:campus_eats_mobile/features/admin/data/staff_remote_data_source.dart';

import 'staff_event.dart';
import 'staff_state.dart';

class StaffBloc extends Bloc<StaffEvent, StaffState> {
  StaffBloc(this.remote) : super(const StaffInitial()) {
    on<StaffCreationRequested>(
      _onStaffCreationRequested,
      transformer: droppable(),
    );
  }

  final StaffRemoteDataSource remote;

  Future<void> _onStaffCreationRequested(
    StaffCreationRequested event,
    Emitter<StaffState> emit,
  ) async {
    emit(const StaffCreating());

    try {
      final staff = await remote.createStaff(event.data);
      emit(StaffCreationSuccess(staff));
    } on DioException catch (error) {
      emit(StaffCreationFailure(mapDioError(error)));
    } on FormatException {
      emit(const StaffCreationFailure(ServerFailure('Réponse API invalide')));
    }
  }
}
