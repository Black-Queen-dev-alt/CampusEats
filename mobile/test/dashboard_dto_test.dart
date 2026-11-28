import 'package:flutter_test/flutter_test.dart';
import 'package:campus_eats_mobile/features/admin/data/dashboard_dto.dart';

void main() {
  test('maps dashboard counters from the API response', () {
    final dashboard = DashboardDto.fromJson({
      'date': '2026-11-28',
      'ordersToday': 3,
      'ordersByStatus': {'received': 1, 'preparing': 1, 'ready': 1},
      'publishedMenus': 2,
      'totalMenus': 4,
      'availableSlots': 5,
      'fullSlots': 1,
      'ordersEvolution': [
        {'date': '2026-11-28', 'count': 3},
      ],
      'recentOrders': [],
      'totalOrderValueInFcfa': 200,
    });

    expect(dashboard.ordersToday, 3);
    expect(dashboard.ordersByStatus['received'], 1);
    expect(dashboard.publishedMenus, 2);
    expect(dashboard.totalMenus, 4);
    expect(dashboard.availableSlots, 5);
    expect(dashboard.fullSlots, 1);
    expect(dashboard.ordersEvolution.single.count, 3);
    expect(dashboard.totalOrderValueInFcfa, 200);
  });
}
