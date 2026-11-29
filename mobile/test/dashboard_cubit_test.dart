import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:campus_eats_mobile/features/admin/domain/dashboard.dart';
import 'package:campus_eats_mobile/features/admin/domain/dashboard_repository.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/dashboard_cubit.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockDashboardRepository repository;

  const dashboard = Dashboard(
    date: '2026-11-29',
    ordersToday: 2,
    ordersByStatus: {'received': 1, 'ready': 1},
    publishedMenus: 1,
    totalMenus: 2,
    availableSlots: 3,
    fullSlots: 1,
    ordersEvolution: [DailyOrderCount(date: '2026-11-29', count: 2)],
    recentOrders: [],
    totalOrderValueInFcfa: 1500,
  );

  setUp(() {
    repository = MockDashboardRepository();
  });

  blocTest<DashboardCubit, DashboardState>(
    'emits loading then loaded when dashboard data is available',
    build: () {
      when(() => repository.getDashboard()).thenAnswer((_) async => dashboard);
      return DashboardCubit(repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<DashboardLoading>(),
      isA<DashboardLoaded>().having(
        (state) => state.dashboard.ordersToday,
        'orders today',
        2,
      ),
    ],
  );

  blocTest<DashboardCubit, DashboardState>(
    'emits a visible error state when dashboard loading fails',
    build: () {
      when(
        () => repository.getDashboard(),
      ).thenThrow(Exception('network unavailable'));
      return DashboardCubit(repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<DashboardLoading>(),
      isA<DashboardError>().having(
        (state) => state.message,
        'message',
        'Impossible de charger le tableau de bord. Vérifiez votre connexion.',
      ),
    ],
  );
}
