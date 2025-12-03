import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';

const String TotalOutstandingActivityServiceurl = "api/ActivitySelectByCardCode";
const String TotalOutstandingSalesOpportunityServiceurl = "api/SelectByCardCode";
const String TotalOutstandingStagesServiceServiceurl = "api/SelectByOpprId";
const String TotalOutstandingCloseReasonUrl= "RFCOpportunity";
const String TotalOustandingAllUrl= "api/TotalOutStanding/fetch";
const String TotalOustandingCountUrl= "api/TotalOutStandingCount/fetch";
const String TotalOutstandingInvoiceUrl= "api/totalOutstandingInvoiceDetails";

class TotalOutstandingAllService {


  static Future<http.Response> selectActivityByCardCode(
      String cardCode) async {
    try {
      final url =
          "$TotalOutstandingActivityServiceurl?cardCode=$cardCode";

      final response = await ApihttpService.get(url);

      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectSalesOpportunityByCardCode(
      String cardCode) async {
    try {
      final url =
          "$TotalOutstandingSalesOpportunityServiceurl?cardCode=$cardCode";

      final response = await ApihttpService.get(url);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectStagesByOpprId(
      String opprId) async {
    try {
      final url =
          "$TotalOutstandingStagesServiceServiceurl?opprId=$opprId";

      final response = await ApihttpService.get(url);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response>closeReason () async {
    try {
      final url =
          "$TotalOutstandingCloseReasonUrl";

      final response = await ApihttpService.get(url);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }

  }
  static Future<http.Response> selectAllTotalOutstanding(Map<String, dynamic> data) async {
    try {
      final url =
          "$TotalOustandingAllUrl";
      final response = await ApihttpService.post(url,data);
      print('response------------------in total lead: $url');
      print('response------------------in total lead: $response');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectAllTotalOutstandingCount(Map<String, dynamic> data) async {
    try {
      final url =
          "$TotalOustandingCountUrl";
      final response = await ApihttpService.post(url,data);
      print('response------------------in total lead: $url');
      print('response------------------in total lead: $response');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectInviceByCardCode(
      String cardCode) async {
    try {
      final url =
          "$TotalOutstandingInvoiceUrl?cardCode=$cardCode";

      final response = await ApihttpService.get(url);

      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
}