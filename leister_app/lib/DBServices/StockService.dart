
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/http.dart'; // Replace with your actual ApiService file path
const String selectStockAllUrl = "api/Stock/fetch";
const String getStockByUserIdUrl = "api/StockEvent/getByUserId";
const String AddStockByActivityUrl = "api/StockEvent/";
const String getStockEventByUserIdUrl = "api/StockEvent/getstockitem";


class StockService {
  static Future<http.Response> selectAllStock(Map<String, dynamic> data) async {
    try {
      final url =
          "$selectStockAllUrl";
      final response = await ApihttpService.post(url,data);
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      return response;
    } catch (error) {
      print('Error in selectLeadAssigned: $error');
      throw error;
    }
  }
  static Future<http.Response> getStockByStockeventid(String stockid) async {
    try {
      final url = "$getStockEventByUserIdUrl/$stockid";
      final response = await ApihttpService.get(url);
      return response;
    } catch (error) {
      print('service item   Error in getStockByStockeventid: $error');
      throw error;
    }
  }
  static Future<http.Response> AddStockActivity( String stockEventId, Map<String, dynamic> data) async {
    try {
      final url = "$AddStockByActivityUrl$stockEventId/addstockeventActivity";
      final response = await ApihttpService.put(url,  data);  // Now it's a string
      // print('Response URL: $url');
      // print('Response Status Code: ${response.statusCode}');
      // print('Response Body: ${response.body}');

      return response;
    } catch (error) {
      print('Error in AddStock: $error');
      throw error;
    }
  }

}
