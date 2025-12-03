import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';

const String selectAssignLeadUrl = "api/AssignedLeadTable/fetch";
const String AddLeadAssignUrl = "api/editAssignedleads";
const String SelectAdminAssignLeadUrl = "api/leads/AssignedLeadsAll";
const String SelectAssignLeadNotificationUrl = "api/notifications/update";

class AssignLeadService {
  static Future<http.Response> selectAssignLeadReport(
      Map<String, dynamic> data) async {
    {
      try {
        final url = "$selectAssignLeadUrl";
        // print('Response URL AL  $url');
        final response = await ApihttpService.post(url, data);
        print('Response URL AL  $url');
        print('Response Status AL : ${response.statusCode}');
        print('Response Body : ${response.body}');
        return response;
      } catch (error) {
        print('Error in getExposByUserId: $error');
        throw error;
      }
    }
  }

  static Future<http.Response> addleadassigned(String leadId, String status,
      String reason,String fromDate,String accpetedRemark, Map<String, dynamic> data) async {
    try {
      final url = "$AddLeadAssignUrl/$leadId?status=$status&reason=$reason&fromDate=$fromDate&accpetedRemark=$accpetedRemark";

      final response = await ApihttpService.put(url, data);
      print('Response URL AL  $url');
      print('Response Status AL : ${response.statusCode}');
      print('Response Body : ${response.body}');
      return response;
    } catch (error) {
      print('Error in addExhibitionToPortal: $error');
      throw error;
    }
  }

  static Future<http.Response> selectAdminAssignedLeads(String status, String leadStatus,
      String startDate,String endDate ) async {
    try {
      final url = "$SelectAdminAssignLeadUrl?status=$status&leadStatus=$leadStatus&startDate=$startDate&endDate=$endDate";
     print('*****AssignAllleads******${url}');
      final response = await ApihttpService.get(url);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response>selectAssignLeadNotification(String leadId,Map<String, dynamic> data) async {
    try {
      final url = "$SelectAssignLeadNotificationUrl/$leadId";
      final response = await ApihttpService.put(url, data);

      // // Debug information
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
