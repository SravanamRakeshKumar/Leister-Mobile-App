import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ServiceLayerService/ServiceLayerServicehttp.dart';
import 'dart:convert';

const String selectBPServiceUrl = "/BusinessPartners";
const String enquiryleadUrl = "/OLED";
const String updateleadUrl = "/OLED";
class UnassignedBPService {
  // static Future<http.Response> selectBusinessPartner(
  //      String u_BLine, String groupCode, String salesPersonCode) async {
  //   try {
  //     String filteredBline = (u_BLine == "ALL") ? "" : u_BLine;
  //     String filteredGroupCode = (groupCode == "1") ? "" : groupCode;
  //
  //     List<String> filters = [];
  //     if (salesPersonCode.isNotEmpty) filters.add("SalesPersonCode eq $salesPersonCode");
  //     if (filteredGroupCode.isNotEmpty) filters.add("GroupCode eq $filteredGroupCode");
  //     if (filteredBline.isNotEmpty) filters.add("U_BLine eq '$filteredBline'");
  //     String queryString = filters.isNotEmpty ? "\$filter=${filters.join(" and ")}" : "";
  //     String url = "$selectBPServiceUrl?$queryString";
  //
  //     print("Fetching BP data from: $url");
  //
  //     final response = await ServiceLayerService.get(url, sessionId);
  //     return response;
  //   } catch (error) {
  //     print('Error in selectBusinessPartner: $error');
  //     throw error;
  //   }
  // }
  static Future<http.Response> addEnquiry(Map<String, dynamic> data) async {
    try {
      final String jsonData = jsonEncode(data);
      final response = await ServiceLayerServiceHttp.post(enquiryleadUrl, data);  // Now it's a string
      print('Response URL: $enquiryleadUrl');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }
  static Future<http.Response> updatenquirty(String cardcode ,Map<String, dynamic> data) async {
    try {
      final url = "$updateleadUrl('$cardcode')";
      print('Response URL: $url');
      final response = await ServiceLayerServiceHttp.patch(url, data);  // Pass raw data (not encoded)
      print('Response URL: $url');
      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in addActivity: $error');
      throw error;
    }
  }

}
