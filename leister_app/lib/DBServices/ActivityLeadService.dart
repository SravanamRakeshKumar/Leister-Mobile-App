import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';

const String ActivityLeadBPServiceUrl = "api/DashboardActivityTable/fetch";
const String ActivityLeadBPCountServiceUrl = "api/DashboardActivityCount/fetch";
const String ActivityLeadSOServiceUrl = "api/DashboardActivityTable/fetch";
const String ActivityLeadSOCountServiceUrl = "api/DashboardActivityCount/fetch";
class ActivityLeadService {

  static Future<http.Response> selectActivityLeadBP(Map<String, dynamic> data) async {
    try {
      final url = "$ActivityLeadBPServiceUrl";
      final response = await ApihttpService.post(url,data);
      print('---ActivityLeadBP---${url}');

      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectActivityLeadBPCount(Map<String, dynamic> data) async {
    try {
      final url = "$ActivityLeadBPCountServiceUrl";
      final response = await ApihttpService.post(url,data);
      print('---ActivityLeadBPCount---${url}');
      print('---selectActivityLeadBPCount---${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectActivityLeadSO(Map<String, dynamic> data) async {
    try {
      final url = "$ActivityLeadBPServiceUrl";
      final response = await ApihttpService.post(url,data);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectActivityLeadSOCount(Map<String, dynamic> data) async {
    try {
      final url = "$ActivityLeadBPCountServiceUrl";
      final response = await ApihttpService.post(url,data);
      print('---url---${url}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }



}


