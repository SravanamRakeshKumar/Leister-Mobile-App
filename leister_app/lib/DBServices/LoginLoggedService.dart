import "package:http/http.dart" as http;
import 'package:leister_app/DBServices/http.dart';

const String selectUserLoggedUrl = "api/users";
const String updatePasswordUrl = "api/users";

class LoginLoggedService {

//Get ALl
  static Future<http.Response> selectLogin(String costCenter,
      String logged) async {
    try {
      final url = "$selectUserLoggedUrl/$costCenter/$logged";
      final response = await ApihttpService.get(url);
      print('logged Response URL Today: $url');
      print('logged Response Status Code: ${response.statusCode}');
      print('logged Response Body Today: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> updatePassword(String costCenter, String logged,
      Map<String, dynamic> data) async {
    try {
      final url = "$updatePasswordUrl/$costCenter/$logged";
      final response = await ApihttpService.post(url, data);
      print('Response URL AL  $url');
      print('Response Status AL : ${response.statusCode}');
      print('Response Body : ${response.body}');
      return response;
    } catch (error) {
      print('Error in addExhibitionToPortal: $error');
      throw error;
    }
  }
}