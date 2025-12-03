import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';

const String DashboardSalesOpportunityServiceUrl = "api/DashboardOpportunity/fetch";
const String DashboardSalesOpportunityCountServiceUrl = "api/DashboardOpportunityCount/fetch";

class DashboardSalesOpportunityService {

  static Future<http.Response> selectDashboardSalesOpportunity(Map<String, dynamic> data) async {
    try {
      final url = "$DashboardSalesOpportunityServiceUrl";
      final response = await ApihttpService.post(url,data);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectDashboardSalesOpportunityCount(Map<String, dynamic> data) async {
    try {
      final url = "$DashboardSalesOpportunityCountServiceUrl";
      final response = await ApihttpService.post(url,data);
      print('---url---${url}');
      print('---DashboardSalesOpportunityCountServiceUrl---${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }



}


