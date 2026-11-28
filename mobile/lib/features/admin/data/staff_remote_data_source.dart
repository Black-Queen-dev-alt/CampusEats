import 'package:campus_eats_mobile/core/network/api_client.dart';

class StaffRemoteDataSource {
  const StaffRemoteDataSource(this.apiClient);

  final ApiClient apiClient;

  Future<Map<String, dynamic>> createStaff(Map<String, dynamic> data) async {
    final response = await apiClient.post<dynamic>('/admin/users', data: data);

    final body = response.data;
    final userData = body is Map ? (body['data'] ?? body) : body;

    if (userData is! Map) {
      throw const FormatException(
        'Réponse API de création du personnel invalide',
      );
    }

    return Map<String, dynamic>.from(userData);
  }
}
