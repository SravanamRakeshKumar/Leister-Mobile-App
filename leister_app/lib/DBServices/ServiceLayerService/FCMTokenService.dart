import 'dart:convert';
import 'package:http/http.dart' as http;
import '../http.dart';

class FCMTokenService {
  static const String addTokenUrl = "api/token"; // API endpoint for adding tokens
  static const String getTokenUrl = "api/token/salesperson"; // API endpoint for fetching tokens by salespersonCode
  static const String DeActiveTokenUrl = "api/deactivate";
  /// 🔹 **POST: Add FCM Token**
  static Future<http.Response> addToken(String userId, String fcmToken, String salespersonCode, String deviceId,String source) async {
    try {
      Map<String, dynamic> data = {
        "userId": userId,
        "token": fcmToken,
        "salespersonCode": salespersonCode,
        "deviceId": deviceId,
        "source":source
      };

      final response = await ApihttpService.post(addTokenUrl, data);

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('🚨 Error in addToken: $error');
      throw error;
    }
  }

  /// 🔹 **GET: Fetch FCM Tokens by Salesperson Code**
  static Future<List<dynamic>> getTokensBySalesperson(String salespersonCode) async {
    try {
      final response = await ApihttpService.get('$getTokenUrl/$salespersonCode');

      if (response.statusCode == 200) {
        List<dynamic> tokens = jsonDecode(response.body);
        print('Fetched Tokens: $tokens');
        return tokens;
      } else {
        print('❌ Failed to fetch tokens: ${response.statusCode}');
        return [];
      }
    } catch (error) {
      print('🚨 Error in getTokensBySalesperson: $error');
      throw error;
    }
  }

  static Future<http.Response> addDeActive(
      Map<String, dynamic> data) async {
    try {
        final url = "$DeActiveTokenUrl";
        final response = await ApihttpService.post(url, data);
        return response; } catch (error)
    {
      print('Error in selectLeadAssigned: $error'); throw error; } }


}
