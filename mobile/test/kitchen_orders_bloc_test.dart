import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:campus_eats_mobile/features/kitchen/data/kitchen_remote_data_source.dart';
import 'package:campus_eats_mobile/features/kitchen/presentation/bloc/kitchen_orders_bloc.dart';
import 'package:campus_eats_mobile/features/kitchen/presentation/bloc/kitchen_orders_event.dart';
import 'package:campus_eats_mobile/features/kitchen/presentation/bloc/kitchen_orders_state.dart';
import 'package:campus_eats_mobile/features/orders/data/order_dto.dart';

class MockKitchenRemoteDataSource extends Mock
    implements KitchenRemoteDataSource {}

void main() {
  late MockKitchenRemoteDataSource remote;

  setUp(() {
    remote = MockKitchenRemoteDataSource();
  });

  final order = OrderDto(
    id: '1',
    number: 'CE-1',
    timeSlotId: 'slot-1',
    timeSlotLabel: '12:00 - 12:15',
    items: const [],
    total: 0,
    status: 'received',
  );

  blocTest<KitchenOrdersBloc, KitchenOrdersState>(
    'charge les commandes du créneau',
    build: () {
      when(
        () => remote.getSlotOrders(
          slotId: any(named: 'slotId'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          status: any(named: 'status'),
        ),
      ).thenAnswer((_) async => (items: <OrderDto>[order], hasMore: false));
      return KitchenOrdersBloc(remote);
    },
    act: (bloc) {
      bloc.slotId = 'slot-1';
      bloc.add(const KitchenOrdersRequested());
    },
    expect: () => [isA<KitchenOrdersLoading>(), isA<KitchenOrdersLoaded>()],
  );

  blocTest<KitchenOrdersBloc, KitchenOrdersState>(
    'affiche un état vide sans commande',
    build: () {
      when(
        () => remote.getSlotOrders(
          slotId: any(named: 'slotId'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          status: any(named: 'status'),
        ),
      ).thenAnswer((_) async => (items: <OrderDto>[], hasMore: false));
      return KitchenOrdersBloc(remote);
    },
    act: (bloc) {
      bloc.slotId = 'slot-1';
      bloc.add(const KitchenOrdersRequested());
    },
    expect: () => [isA<KitchenOrdersLoading>(), isA<KitchenOrdersEmpty>()],
  );
}
