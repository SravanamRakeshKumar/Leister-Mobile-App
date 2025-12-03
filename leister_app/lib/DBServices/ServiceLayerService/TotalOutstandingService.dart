import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';
import 'package:leister_app/DBServices/http.dart';
const String addActivityUrl ="/Activities";
const String tokenaddActivityUrl ="api/AddactivitiesReminder";
const String addSalesOpportunityUrl="/SalesOpportunities";
const String addstagesUrl = "/SalesOpportunities";
const String addClosingReasonUrl = "/SalesOpportunities";
const String addRemarkUrl = "/SalesOpportunities";

class TotalOutstandingService {
  // static Future<http.Response> selectAllTotalOutstanding(String u_BLine,String groupCode ,String salesPersonCode  ) async {
  //   try {
  //
  //     final url = "$selectAllTotalOutstandingUrl?\$filter=SalesPersonCode eq $salesPersonCode  and GroupCode  eq $groupCode  and U_BLine eq '$u_BLine'";
  //     final response = await ServiceLayerService.get(url);
  //     print('Response URL: $url');
  //     return response;
  //   } catch (error) {
  //     print('Error in getExposByUserId: $error');
  //     throw error;
  //   }
  // }

  static Future<http.Response> addActivity( String cardCode, Map<String, dynamic> data) async {
    try {
      final url = "$addActivityUrl?\$filter=CardCode eq '$cardCode'";
      final response = await ServiceLayerServiceHttp.post(url, data);  // Pass raw data (not encoded)
      print('Response URL: $url');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }
  static Future<http.Response> addTokenActivity(Map<String, dynamic> data) async {
    try {
      final url = "$tokenaddActivityUrl";
      final response = await ApihttpService.post(url,data);  // Pass raw data (not encoded)
      print('Response URL: $url');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }
  static Future<http.Response> addsalesOpportunity (String cardCode, Map<String, dynamic> data) async {
    try {
      final url = "$addSalesOpportunityUrl?\$filter=CardCode eq '$cardCode'";
      final response = await ServiceLayerServiceHttp.post(url, data);  // Pass raw data (not encoded)
      print('Response URL: $url');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }

  static Future<http.Response> addstages(String opprtId ,Map<String, dynamic> data) async {
    try {
      final url = "$addstagesUrl($opprtId)";
      print('Response stages URL: $url');
      final response = await ServiceLayerServiceHttp.patch(url,data);  // Pass raw data (not encoded)
      print('Response stages URL: $url');
      print('Response stages Status Code: ${response.statusCode}');
      print('Responsestages  Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }
  static Future<http.Response> addCloseReason(String opprtId ,Map<String, dynamic> data) async {
    try {
      final url = "$addClosingReasonUrl($opprtId)";
      print('Response URL: $url');
      final response = await ServiceLayerServiceHttp.patch(url,data);  // Pass raw data (not encoded)
      print('Response URL: $url');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }
  static Future<http.Response> addRemark(String opprtId ,Map<String, dynamic> data) async {
    try {
      final url = "$addRemarkUrl($opprtId)";
      print('Response URL: $url');
      final response = await ServiceLayerServiceHttp.patch(url, data);  // Pass raw data (not encoded)
      // print('Response URL: $url');
      // print('Response Status Code: ${response.statusCode}');
      // print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }

}
