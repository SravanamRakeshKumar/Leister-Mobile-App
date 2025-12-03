import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';
const String MyActivityAllUrl = "api/MyActivity/fetch";
const String MyActivityTodayUrl = "api/MyActivity/fetch";
const String MyActivityUpcomingUrl ="api/MyActivity/fetch";


class MyActivityService {
  static Future<http.Response> selectToday(Map<String, dynamic> data) async {
    try {
      final url = "$MyActivityAllUrl";
      final response = await ApihttpService.post(url,data);
      // print('Response URL ALl: $url');
      // print('Response Status Code Today: ${response.statusCode}');
      // print('Response Body Today: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectAll(Map<String, dynamic> data) async {
    try {
      final url = "$MyActivityAllUrl";
      final response = await ApihttpService.post(url,data);
      print('Response URL ALl: $url');
      print('Response Status Code Today: ${response.statusCode}');
      print('Response Body Today: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectUpcoming(Map<String, dynamic> data) async {
    try {
      final url = "$MyActivityUpcomingUrl";
      final response = await ApihttpService.post(url,data);
      // print('Response URL ALl: $url');
      // print('Response Status Code Today: ${response.statusCode}');
      // print('Response Body Today: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
}

