import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';
import 'dart:convert';

const String selectBPServiceUrl = "/BusinessPartners";
const String addActivityUrl ="/Activities";
const String addSalesOpportunityUrl="/SalesOpportunities";
const String addstagesUrl = "/SalesOpportunities";
const String addClosingReasonUrl = "/SalesOpportunities";
const String addRemarkUrl = "/SalesOpportunities";

class BusinessPartnerService {

  // static Future<http.Response> selectBusinessPartner(
  //     String fromdate, String todate,) async {
  //   try {
  //     final String url = "$selectBPServiceUrl?\$filter=CreateDate ge '$fromdate' and CreateDate le '$todate'";
  //     final response = await ServiceLayerService.get(url, sessionId, );  // Pass raw data (not encoded)
  //     return response;
  //   } catch (error) {
  //     print('Error in addActivity: $error');
  //     throw error;
  //   }
  // }
  static Future<http.Response> addsalesOpportunity( String cardCode, Map<String, dynamic> data) async {
    try {
      final url = "$addSalesOpportunityUrl?\$filter=CardCode eq '$cardCode'";
      final response = await ServiceLayerServiceHttp.post(url,data);  // Pass raw data (not encoded)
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
      final response = await ServiceLayerServiceHttp.patch(url, data);  // Pass raw data (not encoded)

      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }
  static Future<http.Response> addRemark(String opprtId ,Map<String, dynamic> data) async {
    try {
      final url = "$addRemarkUrl($opprtId)";
      final response = await ServiceLayerServiceHttp.patch(url, data);  // Pass raw data (not encoded)

      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }

}
