import 'package:campus_eats_mobile/core/network/api_client.dart';
import 'package:campus_eats_mobile/features/menu/data/dish_dto.dart';
import 'package:campus_eats_mobile/features/time_slots/data/time_slot_dto.dart';

class AdminRemoteDataSource {
  const AdminRemoteDataSource(this.apiClient);
  final ApiClient apiClient;

  Future<List<DishDto>> getDishes({int page = 1, int limit = 50}) async {
    final response = await apiClient.get<dynamic>(
      '/dishes',
      queryParameters: {'page': page, 'limit': limit},
    );
    final body = response.data;
    final list = body is Map
        ? (body['data'] ?? body['dishes'] ?? body['items'])
        : body;
    if (list is! List || list.any((item) => item is! Map)) {
      throw const FormatException('Réponse API plats invalide');
    }
    return list
        .cast<Map>()
        .map((item) => DishDto.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<DishDto> createDish(Map<String, dynamic> data) async {
    final response = await apiClient.post<dynamic>('/dishes', data: data);
    final body = response.data;
    final dataMap = body is Map ? (body['data'] ?? body['dish'] ?? body) : body;
    if (dataMap is! Map) {
      throw const FormatException('Réponse API création plat invalide');
    }
    return DishDto.fromJson(Map<String, dynamic>.from(dataMap));
  }

  Future<DishDto> updateDish(String id, Map<String, dynamic> data) async {
    final response = await apiClient.patch<dynamic>('/dishes/$id', data: data);
    final body = response.data;
    final dataMap = body is Map ? (body['data'] ?? body['dish'] ?? body) : body;
    if (dataMap is! Map) {
      throw const FormatException('Réponse API modification plat invalide');
    }
    return DishDto.fromJson(Map<String, dynamic>.from(dataMap));
  }

  Future<List<TimeSlotDto>> getSlots(String date) async {
    final response = await apiClient.get<dynamic>(
      '/time-slots',
      queryParameters: {'date': date},
    );
    final body = response.data;
    final list = body is Map
        ? (body['data'] ?? body['timeSlots'] ?? body['slots'] ?? body['items'])
        : body;
    if (list is! List || list.any((item) => item is! Map)) {
      throw const FormatException('Réponse API créneaux invalide');
    }
    return list
        .cast<Map>()
        .map((item) => TimeSlotDto.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<TimeSlotDto> createSlot(Map<String, dynamic> data) async {
    final response = await apiClient.post<dynamic>('/time-slots', data: data);
    final body = response.data;
    final dataMap = body is Map
        ? (body['data'] ?? body['timeSlot'] ?? body['slot'] ?? body)
        : body;
    if (dataMap is! Map) {
      throw const FormatException('Réponse API création créneau invalide');
    }
    return TimeSlotDto.fromJson(Map<String, dynamic>.from(dataMap));
  }

  Future<TimeSlotDto> updateSlot(String id, Map<String, dynamic> data) async {
    final response = await apiClient.patch<dynamic>(
      '/time-slots/$id',
      data: data,
    );
    final body = response.data;
    final dataMap = body is Map
        ? (body['data'] ?? body['timeSlot'] ?? body['slot'] ?? body)
        : body;
    if (dataMap is! Map) {
      throw const FormatException('Réponse API modification créneau invalide');
    }
    return TimeSlotDto.fromJson(Map<String, dynamic>.from(dataMap));
  }

  Future<Map<String, dynamic>> createMenu(Map<String, dynamic> data) async {
    final response = await apiClient.post<dynamic>('/menus', data: data);
    final body = response.data;
    final dataMap = body is Map ? (body['data'] ?? body['menu'] ?? body) : body;
    if (dataMap is! Map) {
      throw const FormatException('Réponse API menu invalide');
    }
    return Map<String, dynamic>.from(dataMap);
  }

  Future<Map<String, dynamic>> updateMenu(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await apiClient.patch<dynamic>('/menus/$id', data: data);
    final body = response.data;
    final dataMap = body is Map ? (body['data'] ?? body['menu'] ?? body) : body;
    if (dataMap is! Map) {
      throw const FormatException('Réponse API modification menu invalide');
    }
    return Map<String, dynamic>.from(dataMap);
  }
}
