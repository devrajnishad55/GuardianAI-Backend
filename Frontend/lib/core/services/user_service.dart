import 'package:dio/dio.dart';

import '../api/api_client.dart';
import '../api/endpoints.dart';
import 'storage_service.dart';

class UserService {
  Future getProfile(int userId) async {
    final token = await StorageService.getToken();

    return await ApiClient.dio.get(
      "${EndPoints.me}/$userId",
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }
}