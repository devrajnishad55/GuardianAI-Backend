import 'package:dio/dio.dart';

import '../api/api_client.dart';
import '../api/endpoints.dart';

class AuthService {
  // =========================================================
  // REGISTER
  // =========================================================

  static Future<Response> register(
    Map<String, dynamic> data,
  ) async {
    return await ApiClient.dio.post(
      EndPoints.register,
      data: data,
    );
  }

  // =========================================================
  // LOGIN
  // =========================================================

  static Future<Response> login(
    Map<String, dynamic> data,
  ) async {
    return await ApiClient.dio.post(
      EndPoints.login,
      data: data,
    );
  }

  // =========================================================
  // FORGOT PASSWORD
  // =========================================================

  static Future<Response> forgotPassword(
    String email,
  ) async {
    return await ApiClient.dio.post(
      EndPoints.forgotPassword,
      data: {
        "email": email,
      },
    );
  }

  // =========================================================
  // RESET PASSWORD
  // =========================================================

  static Future<Response> resetPassword(
    String token,
    String newPassword,
  ) async {
    return await ApiClient.dio.post(
      EndPoints.resetPassword,
      data: {
        "token": token,
        "new_password": newPassword,
      },
    );
  }
}