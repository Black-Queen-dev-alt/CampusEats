import 'package:campus_eats_mobile/core/network/api_client.dart';
import 'package:campus_eats_mobile/features/orders/data/order_dto.dart';

class KitchenRemoteDataSource {
  const KitchenRemoteDataSource(this.apiClient);

  final ApiClient apiClient;

  Future<({List<OrderDto> items, bool hasMore})> getSlotOrders({
    required String slotId,
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    final response = await apiClient.get<dynamic>(
      '/time-slots/$slotId/orders',
      queryParameters: {
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
      },
    );
    final body = response.data;
    final list = body is Map
        ? (body['data'] ?? body['orders'] ?? body['items'])
        : body;
    if (list is! List || list.any((item) => item is! Map)) {
      throw const FormatException('Réponse API cuisine invalide');
    }
    final items = list
        .cast<Map>()
        .map((item) => OrderDto.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    var hasMore = items.length == limit;
    if (body is Map && body['pagination'] is Map) {
      final pagination = Map<String, dynamic>.from(body['pagination'] as Map);
      final current = pagination['page'];
      final totalPages = pagination['totalPages'];
      if (current is int && totalPages is int) {
        hasMore = current < totalPages;
      }
    }
    return (items: items, hasMore: hasMore);
  }

  Future<OrderDto> changeStatus(String orderId, String status) async {
    final response = await apiClient.patch<dynamic>(
      '/orders/$orderId/status',
      data: {'status': status},
    );
    final body = response.data;
    final data = body is Map ? (body['data'] ?? body['order'] ?? body) : body;
    if (data is! Map) {
      throw const FormatException('Réponse API statut invalide');
    }
    return OrderDto.fromJson(Map<String, dynamic>.from(data));
  }
}
