import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/dashboard.dart';
import '../../domain/dashboard_repository.dart';

sealed class DashboardState {}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  DashboardLoaded(this.dashboard, {required this.refreshedAt});

  final Dashboard dashboard;
  final DateTime refreshedAt;
}

class DashboardError extends DashboardState {
  DashboardError(this.message);

  final String message;
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this.repository) : super(DashboardInitial());

  final DashboardRepository repository;

  Future<void> load() async {
    emit(DashboardLoading());

    try {
      final dashboard = await repository.getDashboard();
      emit(DashboardLoaded(dashboard, refreshedAt: DateTime.now()));
    } catch (error) {
      emit(
        DashboardError(
          'Impossible de charger le tableau de bord. Vérifiez votre connexion.',
        ),
      );
    }
  }

  Future<void> refresh() => load();
}
