import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';
const String selectLeadEnquiryNotificationUrl = "api/notifications/assign";
const String updateLeadEnquiryNotificationUrl = "api/notifications/updateAll";


class LeadEnquiryNotificationService {
  static Future<http.Response> selectLeadEnquiryNotification(Map<String, dynamic> data) async {
    try {
      final url = "$selectLeadEnquiryNotificationUrl";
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
  static Future<http.Response>updateLeadEnquiryNotification(String leadId,Map<String, dynamic> data) async {
    try {
      final url = "$updateLeadEnquiryNotificationUrl/$leadId";
      final response = await ApihttpService.patch(url, data);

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

