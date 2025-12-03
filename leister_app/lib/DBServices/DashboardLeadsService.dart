import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';

const String DashboardLeadsServiceUrl = "api/DashboardLeadsTable/fetch";
const String DashboardLeadsCountServiceUrl = "api/DashboardLeadsCount/fetch";

class DashboardLeadsService {

  static Future<http.Response> selectDashboardleads(Map<String, dynamic> data) async {
    try {
      final url = "$DashboardLeadsServiceUrl";
      final response = await ApihttpService.post(url,data);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectDashboardleadsCount(Map<String, dynamic> data) async {
    try {
      final url = "$DashboardLeadsCountServiceUrl";
      final response = await ApihttpService.post(url,data);
      print('---url---${url}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }



}


