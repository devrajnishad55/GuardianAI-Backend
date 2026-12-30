import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class StorageService {
  static const FlutterSecureStorage storage =
      FlutterSecureStorage();

  static Future<void> saveToken(String token) async {
    await storage.write(
      key: "token",
      value: token,
    );
  }

  static Future<String?> getToken() async {
    return await storage.read(
      key: "token",
    );
  }

  static Future<int?> getUserId() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final decodedToken = JwtDecoder.decode(token);

      final userId = decodedToken["user_id"];

      if (userId == null) {
        return null;
      }

      if (userId is int) {
        return userId;
      }

      return int.tryParse(
        userId.toString(),
      );
    } catch (e) {
      return null;
    }
  }

  static Future<void> logout() async {
    await storage.deleteAll();
  }
}