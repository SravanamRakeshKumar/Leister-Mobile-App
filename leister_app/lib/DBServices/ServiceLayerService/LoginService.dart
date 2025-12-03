import 'package:http/http.dart' as http;
import 'ServiceLayerLoginHttp.dart';

const String addLoginUrl = "/Login";
const String loginUrl = "/SQLQueries('LoginDetails')";

class LoginService {
  // Method to get session ID
  static Future<http.Response> getSessionId(Map<String, dynamic> data) async {
    try {
      final response = await ServiceLayerLoginHttpService.post(addLoginUrl, data);
      print('Response from getSessionId:---- $response');
      return response;
    } catch (error) {
      print('Error in getSessionId: $error');
      throw error;
    }
  }

  // Method to perform login using session ID and code
  // static Future<http.Response> addLogin(String sessionId, String code) async {
  //   try {
  //     final url = "$loginUrl/List?Code='$code'";
  //     final response = await ServiceLayerLoginHttpService.get(url, sessionId);
  //     print('Response URL: $url');
  //     print('Response Status Code: ${response.statusCode}');
  //     print('Response Body: ${response.body}');
  //     return response;
  //   } catch (error) {
  //     print('Error in addLogin: $error');
  //     throw error;
  //   }
  // }
  //
  static Future<http.Response> addLoginPrefer(String code) async {
    try {
      final url = "$loginUrl/List?Code='$code'";
      print('---------Response URL-----${url}');
      final response = await ServiceLayerLoginHttpService.get(url);
      print('Response URL--: $url');
      print('Response Status Code---: ${response.statusCode}');
      print('Response Body---: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addLogin: $error');
      throw error;
    }
  }
}
