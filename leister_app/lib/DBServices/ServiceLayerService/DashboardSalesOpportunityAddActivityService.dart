import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';
import 'package:leister_app/DBServices/http.dart';
const String addActivityUrl ="/Activities";
const String tokenaddActivityUrl ="api/AddactivitiesReminder";

class DashboardSalesOpportunityAddActivityService {

  static Future<http.Response> addActivity(Map<String, dynamic> data) async {
    try {
      final url = "$addActivityUrl";
      final response = await ServiceLayerServiceHttp.post(url, data);  // Pass raw data (not encoded)
      print('Response URL addActivity: $url');
      print('Response Status Code addActivity: ${response.statusCode}');
      print('Response Body addActivity: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }
  static Future<http.Response> addTokenActivity(Map<String, dynamic> data) async {
    try {
      final url = "$tokenaddActivityUrl";
      final response = await ApihttpService.post(url,data);  // Pass raw data (not encoded)
      print('Response URL: $url');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }


}
