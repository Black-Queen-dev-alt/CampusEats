import '../domain/dashboard.dart';

class DashboardDto {
  static Dashboard fromJson(Map<String, dynamic> json) {
    final byStatus = _map(json['ordersByStatus']);

    return Dashboard(
      date: json['date']?.toString() ?? '',
      ordersToday: _int(json['ordersToday']),
      ordersByStatus: {
        for (final entry in byStatus.entries) entry.key: _int(entry.value),
      },
      publishedMenus: _int(json['publishedMenus']),
      totalMenus: _int(json['totalMenus']),
      availableSlots: _int(json['availableSlots']),
      fullSlots: _int(json['fullSlots']),
      ordersEvolution: _list(json['ordersEvolution'])
          .map(
            (item) => DailyOrderCount(
              date: item['date']?.toString() ?? '',
              count: _int(item['count']),
            ),
          )
          .toList(),
      recentOrders: _list(json['recentOrders']).map(_recentOrder).toList(),
      totalOrderValueInFcfa: _int(json['totalOrderValueInFcfa']),
    );
  }

  static RecentOrder _recentOrder(Map<String, dynamic> json) {
    final student = _map(json['studentId']);
    final slot = _map(json['slotId']);

    return RecentOrder(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      status: json['status']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      studentName: student['fullName']?.toString() ?? 'Étudiant inconnu',
      studentEmail: student['email']?.toString() ?? '',
      slotDate: slot['date']?.toString() ?? '',
      startTime: slot['startTime']?.toString() ?? '',
      endTime: slot['endTime']?.toString() ?? '',
    );
  }

  static Map<String, dynamic> _map(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return {};
  }

  static List<Map<String, dynamic>> _list(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static int _int(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
