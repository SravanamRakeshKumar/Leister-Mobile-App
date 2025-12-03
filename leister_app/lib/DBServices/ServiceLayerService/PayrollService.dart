import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';
const String addAttendanceurl ="/AIS_INOUTTIME";
const String updateApprovalUrl ="/AIS_INOUTTIME";

class PayrollService {
  static Future<http.Response> addttendance(Map<String, dynamic> data) async {
    try {
      final url = "$addAttendanceurl";
      print('Response URL: $url');
      final response = await ServiceLayerServiceHttp.post(url, data);
      print('Response URL: $url');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }
  static Future<http.Response> updateApprovalSAP(Map<String, dynamic> data) async {
    try {
      final url = "$updateApprovalUrl";
      print('Response URL: $url');
      final response = await ServiceLayerServiceHttp.post(url, data);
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