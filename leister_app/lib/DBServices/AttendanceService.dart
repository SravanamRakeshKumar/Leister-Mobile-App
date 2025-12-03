import "package:http/http.dart" as http;
import 'package:leister_app/DBServices/http.dart'; // Replace with your actual ApiService file path


const String addAttendanceUrl = "api/Attendance/create";
const String selectAttendanceUrl = "api/Attendance/getByCostCenterandCreatedAt";
const String selectAllAttendanceUrl = "api/Attendance/getByCreatedAt";
const String updateCheckoutUrl = "api/Attendance/updateAttendanceStatus";
const String getEditUrl = "api/Attendance/getByUserId";
const String updateAttendanceUrl = "api/Attendance/updateAllData";
const String disableAttendanceCheckInandCheckOutUrl = "api/Attendance/status";

class AttendanceService {
  //Add
  static Future<http.Response> addAttendance(Map<String, dynamic> data) async {
    try {
      final url = "$addAttendanceUrl";
      final response = await ApihttpService.post(url, data);
      print('Response Status Code: ${url}');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addExhibitionToPortal: $error');
      throw error;
    }
  }

//Get
  static Future<http.Response> selectAttendance(String costCenter,String createdAt) async {
    try {
      final url = "$selectAttendanceUrl/costCenter/$costCenter/createdAt/$createdAt";

      final response = await ApihttpService.get(url);
      print('Response URL Today: $url');
      print('Response Status Code Today: ${response.statusCode}');
      print('Response Body Today: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }

//Get ALl
  static Future<http.Response> selectAllAttendance(String createdAt) async {
    try {
      final url = "$selectAllAttendanceUrl/createdAt/$createdAt";

      final response = await ApihttpService.get(url);
      print('Response URL Today: $url');
      print('Response Status Code Today: ${response.statusCode}');
      print('Response Body Today: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }

  //update checkout Url
  static Future<http.Response> updatecheckout(String empId,
      String attendancesDate, Map<String, dynamic> data) async {
    try {
      final url = "$updateCheckoutUrl/$empId/$attendancesDate";
      final response = await ApihttpService.put(url, data);
      return response;
    } catch (error) {
      print('Error in addExhibitionToPortal: $error');
      throw error;
    }
  }

  static Future<http.Response> selectViewAttendance(String id) async {
    try {
      final url = "$getEditUrl/id/$id";

      final response = await ApihttpService.get(url);
      print('Response URL Today: $url');
      print('Response Status Code Today: ${response.statusCode}');
      print('Response Body Today: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }

//updateAttendance All DAta
  static Future<http.Response> updateAttendance(String id, Map<String, dynamic> data) async {
    try {
      final url = "$updateAttendanceUrl/$id";
      final response = await ApihttpService.put(url, data);
      print('Response URL Today: $url');
      print('Response Status Code Today: ${response.statusCode}');
      print('Response Body Today: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addExhibitionToPortal: $error');
      throw error;
    }
  }
  //disable
  static Future<http.Response> selectdisable(String empId,
      String attendancesDate) async {
    try {
      final url = "$disableAttendanceCheckInandCheckOutUrl/$empId/$attendancesDate";
      final response = await ApihttpService.get(url );
      print('Response URL Today: $url');
      print('Response Status Code Today: ${response.statusCode}');
      print('Response Body Today: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addExhibitionToPortal: $error');
      throw error;
    }
  }
}