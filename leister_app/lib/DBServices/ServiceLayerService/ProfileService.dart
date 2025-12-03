import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';
import 'dart:convert';

const String updateleadUrl = "/EmployeesInfo";
class ProfileService {

  static Future<http.Response> selectProfile(String employeeId ,Map<String, dynamic> data) async {
    try {
      final url = "$updateleadUrl($employeeId)";
      print('Profile URL: $url');
      final response = await ServiceLayerServiceHttp.patch(url, data);  // Pass raw data (not encoded)
      print('Profile URL: $url');
      print('Profile Status Code: ${response.statusCode}');
      print('Profile Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }

}
