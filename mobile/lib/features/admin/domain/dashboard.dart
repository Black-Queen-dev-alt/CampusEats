class Dashboard {
  const Dashboard({
    required this.date,
    required this.ordersToday,
    required this.ordersByStatus,
    required this.publishedMenus,
    required this.totalMenus,
    required this.availableSlots,
    required this.fullSlots,
    required this.ordersEvolution,
    required this.recentOrders,
    required this.totalOrderValueInFcfa,
  });

  final String date;
  final int ordersToday;
  final Map<String, int> ordersByStatus;
  final int publishedMenus;
  final int totalMenus;
  final int availableSlots;
  final int fullSlots;
  final List<DailyOrderCount> ordersEvolution;
  final List<RecentOrder> recentOrders;
  final int totalOrderValueInFcfa;
}

class DailyOrderCount {
  const DailyOrderCount({required this.date, required this.count});

  final String date;
  final int count;
}

class RecentOrder {
  const RecentOrder({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.studentName,
    required this.studentEmail,
    required this.slotDate,
    required this.startTime,
    required this.endTime,
  });

  final String id;
  final String status;
  final DateTime? createdAt;
  final String studentName;
  final String studentEmail;
  final String slotDate;
  final String startTime;
  final String endTime;
}
