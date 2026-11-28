import 'package:campus_eats_mobile/core/network/api_client.dart';
import 'package:campus_eats_mobile/features/menu/data/dish_dto.dart';
import 'package:campus_eats_mobile/features/menu/data/menu_dto.dart';
import 'package:campus_eats_mobile/features/time_slots/data/time_slot_dto.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'dashboard_dto.dart';
import '../domain/dashboard.dart';

class AdminRemoteDataSource {
  const AdminRemoteDataSource(this.apiClient);
  final ApiClient apiClient;
  Future<Dashboard> getDashboard() async {
    final response = await apiClient.get<dynamic>('/admin/dashboard');
    final body = response.data;

    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Réponse API Dashboard invalide');
    }

    return DashboardDto.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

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

  Future<DishDto> createDish(Map<String, dynamic> data, {XFile? image}) async {
    final payload = Map<String, dynamic>.from(data);
    if (image != null) payload['photoUrl'] = await uploadDishImage(image);

    final response = await apiClient.post<dynamic>('/dishes', data: payload);
    final body = response.data;
    final dataMap = body is Map ? (body['data'] ?? body['dish'] ?? body) : body;
    if (dataMap is! Map) {
      throw const FormatException('Réponse API création plat invalide');
    }
    return DishDto.fromJson(Map<String, dynamic>.from(dataMap));
  }

  Future<DishDto> updateDish(
    String id,
    Map<String, dynamic> data, {
    XFile? image,
  }) async {
    final payload = Map<String, dynamic>.from(data);
    if (image != null) payload['photoUrl'] = await uploadDishImage(image);

    final response = await apiClient.patch<dynamic>(
      '/dishes/$id',
      data: payload,
    );
    final body = response.data;
    final dataMap = body is Map ? (body['data'] ?? body['dish'] ?? body) : body;
    if (dataMap is! Map) {
      throw const FormatException('Réponse API modification plat invalide');
    }
    return DishDto.fromJson(Map<String, dynamic>.from(dataMap));
  }

  Future<String> uploadDishImage(XFile image) async {
    final extension = image.name.split('.').last.toLowerCase();
    final subtype = extension == 'jpg' ? 'jpeg' : extension;
    final response = await apiClient.post<dynamic>(
      '/dishes/image',
      data: FormData.fromMap({
        'image': MultipartFile.fromBytes(
          await image.readAsBytes(),
          filename: image.name,
          contentType: DioMediaType('image', subtype),
        ),
      }),
    );
    final body = response.data;
    final data = body is Map ? body['data'] : null;
    final photoUrl = data is Map ? data['photoUrl'] : null;
    if (photoUrl is! String || photoUrl.isEmpty) {
      throw const FormatException('Réponse API téléversement photo invalide');
    }
    return photoUrl;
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

  Future<MenuDto?> getMenu(String date) async {
    try {
      final response = await apiClient.get<dynamic>(
        '/menus',
        queryParameters: {'date': date},
      );
      final body = response.data;
      final data = body is Map ? body['data'] : null;
      if (data is! Map) {
        throw const FormatException('Réponse API menu invalide');
      }
      return MenuDto.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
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
