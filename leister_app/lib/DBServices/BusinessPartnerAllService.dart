import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart';
const String SelectBussinessPartnerUrl= "api/getAllBP";
const String SelectAllBussinessPartnerUrl= "api/getAllBP/fetch";
const String SelectAdminAllBussinessPartnerUrl= "api/bpmaster/all";
const String BussinessPartnerActivityServiceurl = "api/ActivitySelectByCardCode";
const String BussinessPartnerSalesOpportunityServiceurl = "api/SelectByCardCode";
const String BussinessPartnerStagesServiceServiceurl = "api/SelectByOpprId";
const String BussinessPartnerCloseReasonUrll = "RFCOpportunity";


class BusinessPartnerAllService {
  static Future<http.Response> selectAllBussinessPartner(Map<String, dynamic> data) async {
    try {
      final url =
          "$SelectAllBussinessPartnerUrl";
      final response = await ApihttpService.post(url,data);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectBusinessPartner() async {
    try {
      final url =
          "$SelectBussinessPartnerUrl";
      final response = await ApihttpService.get(url);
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
  static Future<http.Response> selectAdminAllBussinessPartner() async {
    try {
      final url =
          "$SelectAdminAllBussinessPartnerUrl";
      final response = await ApihttpService.get(url);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> selectActivityByCardCode(
      String cardCode) async {
    try {
      final url =
          "$BussinessPartnerActivityServiceurl?cardCode=$cardCode";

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
          "$BussinessPartnerSalesOpportunityServiceurl?cardCode=$cardCode";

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
          "$BussinessPartnerStagesServiceServiceurl?opprId=$opprId";

      final response = await ApihttpService.get(url);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> closeReason() async {
    try {
      final url =
          "$BussinessPartnerCloseReasonUrll";

      final response = await ApihttpService.get(url);
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
 


}