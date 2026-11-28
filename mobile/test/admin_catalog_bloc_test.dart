import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:campus_eats_mobile/features/admin/data/admin_remote_data_source.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/admin_catalog_bloc.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/admin_catalog_event.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/admin_catalog_state.dart';
import 'package:campus_eats_mobile/features/menu/data/dish_dto.dart';
import 'package:campus_eats_mobile/features/menu/data/menu_dto.dart';
import 'package:campus_eats_mobile/features/time_slots/data/time_slot_dto.dart';

class MockAdminRemoteDataSource extends Mock implements AdminRemoteDataSource {}

void main() {
  late MockAdminRemoteDataSource remote;

  setUp(() {
    remote = MockAdminRemoteDataSource();
  });

  const dish = DishDto(
    id: 'dish-1',
    name: 'Menu du jour',
    description: 'Plat complet',
    priceInFcfa: 800,
    category: 'plat',
    allergens: [],
    isVegetarian: false,
    isActive: true,
    isAvailable: true,
    dailyStockUsed: 0,
  );

  const slot = TimeSlotDto(
    id: 'slot-1',
    date: '2026-11-27',
    startTime: '12:00',
    endTime: '12:15',
    capacity: 20,
    reservedCount: 0,
  );

  blocTest<AdminCatalogBloc, AdminCatalogState>(
    'charge le catalogue et les crÃ©neaux',
    build: () {
      when(
        () => remote.getDishes(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => const [dish]);
      when(
        () => remote.getSlots('2026-11-27'),
      ).thenAnswer((_) async => const [slot]);
      when(() => remote.getMenu('2026-11-27')).thenAnswer((_) async => null);
      return AdminCatalogBloc(remote);
    },
    act: (bloc) => bloc.add(const AdminCatalogRequested('2026-11-27')),
    expect: () => [isA<AdminCatalogLoading>(), isA<AdminCatalogLoaded>()],
  );

  blocTest<AdminCatalogBloc, AdminCatalogState>(
    'affiche un Ã©tat vide',
    build: () {
      when(
        () => remote.getDishes(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => const []);
      when(
        () => remote.getSlots('2026-11-27'),
      ).thenAnswer((_) async => const []);
      when(() => remote.getMenu('2026-11-27')).thenAnswer((_) async => null);
      return AdminCatalogBloc(remote);
    },
    act: (bloc) => bloc.add(const AdminCatalogRequested('2026-11-27')),
    expect: () => [isA<AdminCatalogLoading>(), isA<AdminCatalogEmpty>()],
  );

  blocTest<AdminCatalogBloc, AdminCatalogState>(
    'charge le menu existant pour permettre sa modification',
    build: () {
      when(
        () => remote.getDishes(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => const []);
      when(
        () => remote.getSlots('2026-11-27'),
      ).thenAnswer((_) async => const []);
      when(() => remote.getMenu('2026-11-27')).thenAnswer(
        (_) async => const MenuDto(
          id: 'menu-1',
          date: '2026-11-27',
          dishes: [],
          isPublished: false,
        ),
      );
      return AdminCatalogBloc(remote);
    },
    act: (bloc) => bloc.add(const AdminCatalogRequested('2026-11-27')),
    expect: () => [
      isA<AdminCatalogLoading>(),
      isA<AdminCatalogLoaded>()
          .having((state) => state.menu?.id, 'menu id', 'menu-1')
          .having((state) => state.menuIsPublished, 'publication state', false),
    ],
  );

  blocTest<AdminCatalogBloc, AdminCatalogState>(
    'confirme la mise à jour du menu existant',
    build: () {
      when(
        () => remote.updateMenu('menu-1', any()),
      ).thenAnswer((_) async => <String, dynamic>{});
      return AdminCatalogBloc(remote);
    },
    act: (bloc) => bloc.add(
      const MenuSaved({'items': [], 'isPublished': true}, id: 'menu-1'),
    ),
    expect: () => [
      isA<AdminCatalogSuccess>().having(
        (state) => state.message,
        'success message',
        'Menu mis à jour et publié.',
      ),
    ],
    verify: (_) {
      verify(() => remote.updateMenu('menu-1', any())).called(1);
      verifyNever(() => remote.createMenu(any()));
    },
  );
}
