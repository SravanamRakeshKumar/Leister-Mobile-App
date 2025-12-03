import "package:http/http.dart" as http;
import 'package:leister_app/DBServices/http.dart';


const String addLeaveRequestUrl = "api/leaveRequest/create";
const String selectLeaveRequestUrl = "api/leaveRequest/getByEmpIdandCreatedAt";
const String selectAllLeaveRequestUrl = "api/leaveRequest/getByCreatedAt";
const String selectCountUrl = "api/attendance/count";
const String selectLeaveRequestViewUrl = "api/leaveRequest/getByUserId";
const String updateLeaveRequestUrl = "api/leaveRequest/updateAllData";
const String approvalLeaveRequestUrl = "api/leaveRequest/selectApproval";
const String approvalupdateUrl = "api/leaveRequest/updateapproval";
const String updateleaveRequestSAPUrl = "api/attendances/update";
class LeaveRequestService {
  //Add
  static Future<http.Response> addLeaveRequest(Map<String, dynamic> data) async {
    try {
      final url = "$addLeaveRequestUrl";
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
  static Future<http.Response> selectLeaveRequest(
      String empId,String createdAt ) async {
    try {
    final url = "$selectLeaveRequestUrl/empId/$empId/createdAt/$createdAt";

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
  static Future<http.Response> selectAllLeaveRequest(String createdAt) async {
    try {
      final url = "$selectAllLeaveRequestUrl/createdAt/$createdAt";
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
  static Future<http.Response> selectCount(String userId ) async {
    try {
      final url = "$selectCountUrl/$userId";
      final response = await ApihttpService.get(url);
      print('Response in : $response');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectViewLeaveRequest(String id) async {
    try {
      final url = "$selectLeaveRequestViewUrl/id/$id";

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
  static Future<http.Response> updateLeaveRequest(String id, Map<String, dynamic> data) async {
    try {
      final url = "$updateLeaveRequestUrl/$id";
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
  static Future<http.Response> selectApproval(String status,String createdAt) async {
    try {
      final url = "$approvalLeaveRequestUrl/status/$status/createdAt/$createdAt";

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
  static Future<http.Response> updateApproval(String id,String status,String approvalreason, Map<String, dynamic> data,) async {
    try {
      final url = "$approvalupdateUrl/$id?status=$status&approvalreason=$approvalreason";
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
  static Future<http.Response> updateLeaveRequestSAP(String eid,String date, Map<String, dynamic> data,) async {
    try {
      final url = "$updateleaveRequestSAPUrl?eid=$eid&date=$date";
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
}
