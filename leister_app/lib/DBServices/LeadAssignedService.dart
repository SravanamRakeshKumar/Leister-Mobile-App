import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';


const String UpdateReason = "update-reason";
const String selectAssignLeadNotificationUrl = "api/notifications/update";

class LeadAssignedService {
  static Future<http.Response> updateRemark(String uniqueQueryId, String remark,
      String bline, String region, String salespersonCode,
      Map<String, dynamic> data) async {
    try {
      final url = "$UpdateReason?uniqueQueryId=$uniqueQueryId&remark=$remark&bline=$bline&region=$region&salespersonCode=$salespersonCode";
      final response = await ApihttpService.put(url, data);
      // print('Response URL AL  $url');
      // print('Response Status AL : ${response.statusCode}');
      // print('Response Body : ${response.body}');
      return response;
    } catch (error) {
      print('Error in addExhibitionToPortal: $error');
      throw error;
    }
  }
  static Future<http.Response> updateassignlead(String leadID, String reason,String status,
String salespersonCode,int isConverted,
      Map<String, dynamic> data) async {
    try {
      final url = "$UpdateReason?leadID=$leadID&reason=$reason&status=$status&salespersonCode=$salespersonCode&isConverted=$isConverted";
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
  static Future<http.Response> selectAssignLeadNotification(String leadID,
      Map<String, dynamic> data) async {
    try {
      final url = "$selectAssignLeadNotificationUrl?$leadID";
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
}


