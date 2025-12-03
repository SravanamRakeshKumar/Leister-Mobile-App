import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';


//SalesOpportunity Url
const String SalesOpportunityServiceUrl = "api/SalesOpportunity/fetch";
const String SalesOpportunitySelectbycardCodeServiceUrl = "api/SelectByCardCode";
const String SalesOpportunityHWCServiceUrl = "api/SalesOpportunityCount/fetch";
const String SalesOpportunityHWCCardCodeServiceUrl = "api/SalesOpportunityHWCCardCode";

class SalesOpportunityAllService {

  static Future<http.Response> selectAllSalesOpportunity(Map<String, dynamic> data) async {
    try {
      final url =
          "$SalesOpportunityServiceUrl";
      final response = await ApihttpService.post(url,data);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }

  static Future<http.Response> selectByCardCode(String cardCode) async {
    try {
      final url =
          "$SalesOpportunitySelectbycardCodeServiceUrl?cardCode=$cardCode";

      final response = await ApihttpService.get(url);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }

  static Future<http.Response> selectSalesOpportunityHWC(Map<String, dynamic> data) async {
    try {
      final url = "$SalesOpportunityHWCServiceUrl";
      final response = await ApihttpService.post(url,data);
      print('---url---${url}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectSalesOpportunityHWCCardcode(String fromDate,
      String toDate, String bline, String region, String salespersonId,String cardCode) async {
    try {
      final url =
          "$SalesOpportunityHWCServiceUrl?fromdate=$fromDate&todate=$toDate&bline=$bline&region=$region&salespersonId=$salespersonId&cardCode=$cardCode";
      final response = await ApihttpService.get(url);
      // print('Response URL: $url');
      // print('Response Status Code: ${response.statusCode}');
      // print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }


}


